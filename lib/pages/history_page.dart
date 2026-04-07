import 'package:flutter/material.dart';
import '../services/api_services.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> _datasets = [];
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
      _fetchDatasets();
    } else {
      setState(() {
        _error = 'User tidak ditemukan. Silakan login kembali.';
      });
    }
  }

  /// ============================
  ///   AMBIL DATASETS DARI BACKEND
  /// ============================
  Future<void> _fetchDatasets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Get datasets dari API
      final datasets = await ApiService.getDatasets();

      if (!mounted) return;

      if (datasets.isNotEmpty) {
        setState(() {
          _datasets = datasets.map<Map<String, dynamic>>((e) {
            return {
              'id': e['id'] ?? '',
              'student_name': _safeString(e['student_name']) ?? '-',
              'method': _safeString(e['method']) ?? 'unknown',
              'data': _safeString(e['data']) ?? '-',
              'created_at': _safeString(e['created_at']) ?? '-',
              'uid': e['uid'] ?? '',
            };
          }).toList();

          // Sort by created_at (newest first)
          _datasets.sort((a, b) {
            final timeA = DateTime.tryParse(a['created_at'] ?? '');
            final timeB = DateTime.tryParse(b['created_at'] ?? '');
            if (timeA != null && timeB != null) {
              return timeB.compareTo(timeA);
            }
            return 0;
          });
        });
      } else {
        setState(() {
          _datasets = [];
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat riwayat: ${e.toString()}';
        });
        print('Error detail: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// FIX: Safe string extraction - handle Map/Object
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
  String _formatTime(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'Baru saja';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m yang lalu';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h yang lalu';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d yang lalu';
      } else {
        return dateTime.toString().split('.')[0];
      }
    } catch (e) {
      return timestamp;
    }
  }

  /// Get icon berdasarkan method
  IconData _iconForMethod(String method) {
    switch (method.toLowerCase()) {
      case 'face':
        return Icons.face;
      case 'fingerprint':
        return Icons.fingerprint;
      case 'rfid':
        return Icons.rss_feed;
      default:
        return Icons.info;
    }
  }

  /// Get color berdasarkan method
  Color _colorForMethod(String method) {
    switch (method.toLowerCase()) {
      case 'face':
        return Colors.blue;
      case 'fingerprint':
        return Colors.purple;
      case 'rfid':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFD32F2F);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Dataset'),
        backgroundColor: red,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _isLoading ? null : _fetchDatasets,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorWidget()
              : _datasets.isEmpty
                  ? _buildEmptyWidget()
                  : _buildDatasetsList(),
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
              onPressed: _fetchDatasets,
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
            Icons.history,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada dataset yang terdaftar',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dataset akan muncul saat Anda menambahkan',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _fetchDatasets,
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

  /// Datasets list widget
  Widget _buildDatasetsList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _datasets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _datasets[index];
        final method = (item['method'] ?? 'unknown').toString();
        final name = (item['student_name'] ?? 'Tanpa nama').toString();
        final data = (item['data'] ?? '-').toString();
        final createdAt = (item['created_at'] ?? '').toString();

        final icon = _iconForMethod(method);
        final color = _colorForMethod(method);
        final timeFormatted = _formatTime(createdAt);

        return Card(
          elevation: 1,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: color.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 24),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        method.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data: $data',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  timeFormatted,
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
              _showDatasetDetail(item);
            },
          ),
        );
      },
    );
  }

  /// Show dataset detail
  void _showDatasetDetail(Map<String, dynamic> dataset) {
    final method = (dataset['method'] ?? 'unknown').toString();
    final color = _colorForMethod(method);
    final icon = _iconForMethod(method);
    final timeFormatted = _formatTime(dataset['created_at'] ?? '');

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
                    backgroundColor: color.withOpacity(0.15),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (dataset['student_name'] ?? 'Tanpa nama').toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          timeFormatted,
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
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: color.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Metode Deteksi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      method.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data Deteksi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    (dataset['data'] ?? '-').toString(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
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
