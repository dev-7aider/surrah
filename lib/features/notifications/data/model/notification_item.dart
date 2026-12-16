import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

enum NotificationType {
  budget,
  debt,
  subscription,
  reminder,
  khums,
  goal,
  system;

  String get labelAr {
    switch (this) {
      case NotificationType.budget:
        return 'الميزانية';
      case NotificationType.debt:
        return 'الديون';
      case NotificationType.subscription:
        return 'الاشتراكات';
      case NotificationType.reminder:
        return 'تذكير';
      case NotificationType.khums:
        return 'الخمس';
      case NotificationType.goal:
        return 'الأهداف';
      case NotificationType.system:
        return 'النظام';
    }
  }

  String get labelEn {
    switch (this) {
      case NotificationType.budget:
        return 'Budget';
      case NotificationType.debt:
        return 'Debt';
      case NotificationType.subscription:
        return 'Subscription';
      case NotificationType.reminder:
        return 'Reminder';
      case NotificationType.khums:
        return 'Khums';
      case NotificationType.goal:
        return 'Goals';
      case NotificationType.system:
        return 'System';
    }
  }

  List<List<dynamic>> get icon {
    switch (this) {
      case NotificationType.budget:
        return HugeIcons.strokeRoundedPieChart02;
      case NotificationType.debt:
        return HugeIcons.strokeRoundedCoins01;
      case NotificationType.subscription:
        return HugeIcons.strokeRoundedRepeat;
      case NotificationType.reminder:
        return HugeIcons.strokeRoundedCalendar03;
      case NotificationType.khums:
        return HugeIcons.strokeRoundedMosque01;
      case NotificationType.goal:
        return HugeIcons.strokeRoundedTarget02;
      case NotificationType.system:
        return HugeIcons.strokeRoundedInformationCircle;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.budget:
        return const Color(0xFFF59E0B); // Amber / Orange
      case NotificationType.debt:
        return const Color(0xFFEF4444); // Red
      case NotificationType.subscription:
        return const Color(0xFF3B82F6); // Blue
      case NotificationType.reminder:
        return const Color(0xFF8B5CF6); // Purple
      case NotificationType.khums:
        return const Color(0xFF10B981); // Emerald / Green
      case NotificationType.goal:
        return const Color(0xFF06B6D4); // Cyan
      case NotificationType.system:
        return const Color(0xFF6366F1); // Indigo
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? route;
  final String? routeLabel;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.route,
    this.routeLabel,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    DateTime? createdAt,
    bool? isRead,
    String? route,
    String? routeLabel,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      route: route ?? this.route,
      routeLabel: routeLabel ?? this.routeLabel,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'route': route,
      'routeLabel': routeLabel,
    };
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.system,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
      route: json['route'] as String?,
      routeLabel: json['routeLabel'] as String?,
    );
  }
}
