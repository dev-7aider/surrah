part of '../screens/login_screen.dart';

final loginImageServiceProvider = Provider<ImageService>((ref) {
  return ImageService();
});

class LoginImageNotifier extends Notifier<ImageState> {
  late ImageService _imageService;

  Future<void> takePhoto() async {
    final result = await _imageService.takePhoto();
    if (result != null) {
      final saved = await _imageService.saveImage(result);
      state = state.copyWith(imageFile: result, savedPath: saved);
    }
  }

  Future<void> pickImageFromGallery() async {
    final result = await _imageService.pickImageFromGallery();
    if (result != null) {
      final saved = await _imageService.saveImage(result);
      state = state.copyWith(imageFile: result, savedPath: saved);
    }
  }

  Future<void> pickImage(BuildContext context) async {
    final result = await _imageService.pickImage(context);
    if (result != null) {
      final saved = await _imageService.saveImage(result);
      state = state.copyWith(imageFile: result, savedPath: saved);
    }
  }

  Future<void> saveImage() async {
    if (state.imageFile != null) {
      final saved = await _imageService.saveImage(state.imageFile!);
      state = state.copyWith(savedPath: saved);
    }
  }

  void deleteImage() {
    state = state.copyWith(imageFile: null);
  }

  @override
  ImageState build() {
    _imageService = ref.watch(loginImageServiceProvider);
    return ImageState();
  }
}

final loginImageProvider = NotifierProvider<LoginImageNotifier, ImageState>(
  LoginImageNotifier.new,
);

class LoginImagePicker extends ConsumerWidget {
  const LoginImagePicker({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final image = ref.watch(loginImageProvider);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: l10n.pickImage,
      child: GestureDetector(
        onTap: () async {
          KeyboardService.closeKeyboard();
          context.openBottomSheet(
            child: const SizedBox.shrink(),
            builder: (sheetContext) => CustomBottomSheet(
              title: l10n.pickImage,
              child: ImagePickerDialog(
                onTakePhoto: () async {
                  Navigator.of(sheetContext).pop();
                  await ref.read(loginImageProvider.notifier).takePhoto();
                  ref.read(authStateProvider.notifier).getUser();
                },
                onPickImage: () async {
                  Navigator.of(sheetContext).pop();
                  await ref
                      .read(loginImageProvider.notifier)
                      .pickImageFromGallery();
                  ref.read(authStateProvider.notifier).getUser();
                },
              ),
            ),
          );
        },
        child: Stack(
          children: [
            CircleAvatar(
              backgroundColor: context.secondaryBackground,
              radius: 70,
              child: CircleAvatar(
                backgroundColor: context.placeholderBackground,
                backgroundImage: image.imageFile != null
                    ? Image.file(image.imageFile!).image
                    : null,
                radius: 69,
                child: image.imageFile == null
                    ? HugeIcon(
                        icon: HugeIcons.strokeRoundedUpload04,
                        color: context.purpleIcon,
                        size: 40,
                      )
                    : null,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(AppSpacing.spacing8),
                decoration: BoxDecoration(
                  color: context.secondaryBackgroundSolid,
                  shape: BoxShape.circle,
                ),
                child: HugeIcon(icon: HugeIcons.strokeRoundedCamera02, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
