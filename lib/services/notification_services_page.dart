import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final List<Map<String, String>> _notifications = [
    {
      'title': 'Akses Berhasil',
      'body': 'Pintu kamar dibuka oleh Face Recognition.',
      'time': '5 menit lalu',
      'type': 'success',
    },
    {
      'title': 'Percobaan Gagal',
      'body': 'Fingerprint tidak dikenali sebanyak 3 kali.',
      'time': '30 menit lalu',
      'type': 'warning',
    },
  ];

  List<Map<String, String>> get notifications => List.unmodifiable(_notifications);

  void addDatasetNotification(String method, String name, [String? tagId]) {
    final message = tagId != null 
        ? 'Kartu/data "$name" ($tagId) berhasil didaftarkan'
        : 'Data "$name" berhasil didaftarkan';
    
    _notifications.insert(0, {
      'title': 'Dataset $method Ditambahkan',
      'body': message,
      'time': 'Baru saja',
      'type': 'success',
    });
  }
}
