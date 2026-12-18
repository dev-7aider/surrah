import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pockaw/core/services/google/google_auth_service.dart';
import 'package:pockaw/core/utils/logger.dart';

class DriveFileSummary {
  final String id;
  final String name;
  final DateTime? modifiedTime;
  final int size;

  const DriveFileSummary(this.id, this.name, this.modifiedTime, this.size);

  String get formattedSize {
    if (size <= 0) return '—';
    if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    }
    return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class GoogleDriveService {
  final GoogleAuthService _authService;

  static const String backupFolderName = 'SURRAH Backups';
  static const String _driveApiBase = 'https://www.googleapis.com/drive/v3';
  static const String _uploadApiBase =
      'https://www.googleapis.com/upload/drive/v3';

  String? _cachedFolderId;

  GoogleDriveService(this._authService);

  Future<Map<String, String>?> _headers({bool forceRefresh = false}) =>
      _authService.getAuthHeaders(forceRefresh: forceRefresh);

  /// Sends an authenticated HTTP request, retrying once on 401 with refreshed token.
  Future<http.Response> _authorizedGet(Uri url) async {
    var headers = await _headers();
    if (headers == null) throw Exception('Not authenticated with Google');

    var res = await http.get(url, headers: headers);
    if (res.statusCode == 401) {
      headers = await _headers(forceRefresh: true);
      if (headers != null) {
        res = await http.get(url, headers: headers);
      }
    }
    return res;
  }

  /// Finds or creates the dedicated `SURRAH Backups` folder in the user's Google Drive.
  Future<String> getOrCreateBackupFolderId() async {
    if (_cachedFolderId != null) return _cachedFolderId!;

    var headers = await _headers();
    if (headers == null) throw Exception('Not authenticated with Google');

    final folderQuery = Uri.encodeQueryComponent(
      "mimeType = 'application/vnd.google-apps.folder' and name = '$backupFolderName' and trashed = false",
    );
    final listUrl = Uri.parse(
      '$_driveApiBase/files?spaces=drive&q=$folderQuery&fields=files(id,name)&pageSize=1',
    );

    final listRes = await _authorizedGet(listUrl);
    if (listRes.statusCode == 200) {
      final data = jsonDecode(listRes.body) as Map<String, dynamic>;
      final files = (data['files'] as List?) ?? const [];
      if (files.isNotEmpty) {
        _cachedFolderId = files.first['id'] as String;
        return _cachedFolderId!;
      }
    }

    // Create the folder if it doesn't exist yet
    headers = await _headers();
    if (headers == null) throw Exception('Not authenticated with Google');

    final createRes = await http.post(
      Uri.parse('$_driveApiBase/files'),
      headers: {
        ...headers,
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        'name': backupFolderName,
        'mimeType': 'application/vnd.google-apps.folder',
      }),
    );

    if (createRes.statusCode == 200 || createRes.statusCode == 201) {
      final created = jsonDecode(createRes.body) as Map<String, dynamic>;
      _cachedFolderId = created['id'] as String;
      return _cachedFolderId!;
    }

    throw Exception(
      'Failed to create Google Drive backup folder (${createRes.statusCode}): ${createRes.body}',
    );
  }

  /// Searches Google Drive for all SURRAH / Pockaw backup archives (newest first).
  Future<List<DriveFileSummary>> searchBackups() async {
    try {
      final q = Uri.encodeQueryComponent(
        "mimeType = 'application/zip' and (name contains 'SURRAH_Backup_' or name contains 'Pockaw_Backup_' or name contains 'Pockaw_Auto_Backup') and trashed = false",
      );

      final url = Uri.parse(
        '$_driveApiBase/files?spaces=drive&q=$q&fields=files(id,name,modifiedTime,size)&orderBy=modifiedTime desc&pageSize=25',
      );

      final response = await _authorizedGet(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final files = ((data['files'] as List?) ?? const [])
            .map(
              (f) => DriveFileSummary(
                f['id'] as String,
                f['name'] as String,
                DateTime.tryParse((f['modifiedTime'] as String?) ?? ''),
                f['size'] != null ? int.tryParse('${f['size']}') ?? 0 : 0,
              ),
            )
            .toList();
        Log.i('Found ${files.length} Google Drive backups.', label: 'Drive');
        return files;
      } else {
        throw Exception(
          'Drive search failed (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e, st) {
      Log.e('Search error: $e\n$st', label: 'Drive Error');
      rethrow;
    }
  }

  /// Returns the latest backup zip file on Google Drive, or null if none exist.
  Future<DriveFileSummary?> getLatestBackup() async {
    try {
      final backups = await searchBackups();
      if (backups.isNotEmpty) {
        return backups.first;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Downloads a specific backup `.zip` file from Google Drive into temporary storage.
  Future<File?> downloadBackup(String fileId) async {
    try {
      final url = Uri.parse('$_driveApiBase/files/$fileId?alt=media');
      final response = await _authorizedGet(url);

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final file = File(p.join(tempDir.path, 'drive_restore_$fileId.zip'));
        await file.writeAsBytes(response.bodyBytes);
        return file;
      } else {
        throw Exception(
          'Download failed (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e, st) {
      Log.e('Download error: $e\n$st', label: 'Drive Error');
      return null;
    }
  }

  /// Uploads a backup `.zip` archive into the `SURRAH Backups` folder on Google Drive.
  Future<DriveFileSummary?> uploadBackup(File localFile) async {
    var headers = await _headers();
    if (headers == null) throw Exception('Not authenticated with Google');

    try {
      final folderId = await getOrCreateBackupFolderId();
      final filename = p.basename(localFile.path);
      final size = await localFile.length();

      // 1. Initiate Resumable Upload inside `SURRAH Backups` folder
      final initUrl = Uri.parse(
        '$_uploadApiBase/files?uploadType=resumable&fields=id,name,modifiedTime,size',
      );
      var initRes = await http.post(
        initUrl,
        headers: {
          ...headers,
          'Content-Type': 'application/json; charset=UTF-8',
          'X-Upload-Content-Type': 'application/zip',
          'X-Upload-Content-Length': size.toString(),
        },
        body: jsonEncode({
          'name': filename,
          'mimeType': 'application/zip',
          'parents': [folderId],
        }),
      );

      if (initRes.statusCode == 401) {
        headers = await _headers(forceRefresh: true);
        if (headers == null) throw Exception('Token refresh failed');
        initRes = await http.post(
          initUrl,
          headers: {
            ...headers,
            'Content-Type': 'application/json; charset=UTF-8',
            'X-Upload-Content-Type': 'application/zip',
            'X-Upload-Content-Length': size.toString(),
          },
          body: jsonEncode({
            'name': filename,
            'mimeType': 'application/zip',
            'parents': [folderId],
          }),
        );
      }

      if (initRes.statusCode != 200) {
        throw Exception(
          'Init Drive upload failed (${initRes.statusCode}): ${initRes.body}',
        );
      }

      final uploadUrl = initRes.headers['location'];
      if (uploadUrl == null || uploadUrl.isEmpty) {
        throw Exception('Google Drive upload location header missing');
      }

      // 2. Stream ZIP bytes to the resumable session URL
      final request = http.StreamedRequest('PUT', Uri.parse(uploadUrl));
      request.headers['Content-Length'] = size.toString();
      request.headers['Content-Type'] = 'application/zip';

      final fileStream = localFile.openRead();
      fileStream.listen(
        (chunk) => request.sink.add(chunk),
        onDone: () => request.sink.close(),
        onError: (Object e) {
          request.sink.addError(e);
          request.sink.close();
        },
        cancelOnError: true,
      );

      final uploadRes = await request.send();
      final respBody = await uploadRes.stream.bytesToString();

      if (uploadRes.statusCode == 200 || uploadRes.statusCode == 201) {
        Log.i('Upload successful: $filename', label: 'Drive');
        try {
          final meta = jsonDecode(respBody) as Map<String, dynamic>;
          return DriveFileSummary(
            (meta['id'] as String?) ?? '',
            (meta['name'] as String?) ?? filename,
            DateTime.tryParse((meta['modifiedTime'] as String?) ?? '') ??
                DateTime.now(),
            meta['size'] != null ? int.tryParse('${meta['size']}') ?? size : size,
          );
        } catch (_) {
          return DriveFileSummary('', filename, DateTime.now(), size);
        }
      } else {
        throw Exception(
          'Upload bytes failed (${uploadRes.statusCode}): $respBody',
        );
      }
    } catch (e, st) {
      Log.e('Upload error: $e\n$st', label: 'Drive Error');
      rethrow;
    }
  }

  /// Deletes a backup file from Google Drive.
  Future<bool> deleteBackup(String fileId) async {
    var headers = await _headers();
    if (headers == null) return false;

    try {
      var res = await http.delete(
        Uri.parse('$_driveApiBase/files/$fileId'),
        headers: headers,
      );
      if (res.statusCode == 401) {
        headers = await _headers(forceRefresh: true);
        if (headers != null) {
          res = await http.delete(
            Uri.parse('$_driveApiBase/files/$fileId'),
            headers: headers,
          );
        }
      }
      return res.statusCode == 204 || res.statusCode == 200;
    } catch (e) {
      Log.e('Delete Drive backup failed: $e', label: 'Drive Error');
      return false;
    }
  }
}
