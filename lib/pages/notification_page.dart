import 'package:flutter/material.dart';
import '../services/api_services.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = false;
  String? _error;
  late final String? _userUID;

  @override
  void initState() {
    super.initState();
    _loadUserUID();
  }

  /// ============================
  ///   GET USER UID
  /// ============================
  Future<void> _loadUserUID() async {
    final uid = await ApiService.getUserUID();
    _userUID = uid;
    if (_userUID != null) {
      _fetchNotifications();
    } else {
      setState(() {
        _error = 'User tidak ditemukan. Silakan login kembali.';
      });
    }
  }

  /// ============================
  ///   AMBIL NOTIFIKASI DARI BACKEND
  /// ============================
  Future<void> _fetchNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Get datasets untuk user ini
      final datasets = await ApiService.getDatasets();

      if (!mounted) return;

      if (datasets.isNotEmpty) {
        setState(() {
          // Convert datasets ke notifikasi format
          _notifications = datasets.map<Map<String, dynamic>>((dataset) {
            // FIX: Safely extract values with proper type checking
            final method = _safeString(dataset['method']) ?? 'unknown';
            final studentName = _safeString(dataset['student_name']) ?? '-';
            final data = _safeString(dataset['data']) ?? '-';
            final createdAt = _safeString(dataset['created_at']) ?? '-';

            return {
              'id': dataset['id'] ?? '',
              'title': 'Dataset $method ditambahkan',
              'body': 'Mahasiswa: $studentName',
              'data': 'Data: $data',
              'time': _formatTime(createdAt),
              'type': 'success',
              'method': method,
              'timestamp': createdAt,
            };
          }).toList();

          // Sort by timestamp (newest first)
          _notifications.sort((a, b) {
            final timeA = DateTime.tryParse(a['timestamp'] ?? '');
            final timeB = DateTime.tryParse(b['timestamp'] ?? '');
            if (timeA != null && timeB != null) {
              return timeB.compareTo(timeA);
            }
            return 0;
          });
        });
      } else {
        setState(() {
          _notifications = [];
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat notifikasi: ${e.toString()}';
        });
        print('Error detail: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// FIX: Safe string extraction
  String? _safeString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Map) {
      // Jika value adalah object/map, convert ke string
      return value.toString();
    }
    return value.toString();
  }

  /// Format timestamp ke readable format
  String _formatTime(dynamic timestamp) {
    try {
      if (timestamp is String) {
        final dateTime = DateTime.parse(timestamp);
        final now = DateTime.now();
        final difference = now.difference(dateTime);

        // Show relative time
        if (difference.inMinutes < 1) {
          return 'Baru saja';
        } else if (difference.inMinutes < 60) {
          return '${difference.inMinutes}m yang lalu';
        } else if (difference.inHours < 24) {
          return '${difference.inHours}h yang lalu';
        } else {
          return '${difference.inDays}d yang lalu';
        }
      }
      return '-';
    } catch (e) {
      return '-';
    }
  }

  /// Get color based on method
  Color _accentFor(Map<String, dynamic> item) {
    final method = item['method'] as String?;

    switch (method) {
      case 'face':
        return Colors.blue;
      case 'fingerprint':
        return Colors.purple;
      case 'rfid':
        return Colors.teal;
      default:
        return Colors.green;
    }
  }

  /// Get icon based on method
  IconData _iconFor(Map<String, dynamic> item) {
    final method = item['method'] as String?;

    switch (method) {
      case 'face':
        return Icons.face;
      case 'fingerprint':
        return Icons.fingerprint;
      case 'rfid':
        return Icons.rss_feed;
      default:
        return Icons.check_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFD32F2F);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: red,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _fetchNotifications,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? _buildErrorWidget()
              : _notifications.isEmpty
                  ? _buildEmptyWidget()
                  : _buildNotificationsList(),
    );
  }

  /// Error widget
  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchNotifications,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                'Coba Lagi',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Empty widget
  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada notifikasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifikasi akan muncul saat ada aktivitas',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _fetchNotifications,
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text(
              'Muat Ulang',
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
            ),
          ),
        ],
      ),
    );
  }

  /// Notifications list widget
  Widget _buildNotificationsList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _notifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _notifications[index];
        final accent = _accentFor(item);
        final icon = _iconFor(item);

        return Card(
          elevation: 1,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: accent.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: accent.withOpacity(0.15),
              child: Icon(icon, color: accent, size: 24),
            ),
            title: Text(
              item['title'] as String,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  item['body'] as String,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['data'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['time'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            isThreeLine: true,
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
            onTap: () {
              _showNotificationDetail(item);
            },
          ),
        );
      },
    );
  }

  /// Show notification detail
  void _showNotificationDetail(Map<String, dynamic> notification) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _accentFor(notification).withOpacity(0.15),
                    child: Icon(
                      _iconFor(notification),
                      color: _accentFor(notification),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['title'] as String,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          notification['time'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                notification['body'] as String,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                notification['data'] as String,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
