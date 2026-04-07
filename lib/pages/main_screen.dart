import 'package:flutter/material.dart';
import '../services/api_services.dart';
import 'history_page.dart';
import 'face_detection_page.dart';
import 'fingerprint_detection_page.dart';
import 'rfid_detection_page.dart';
import 'notification_page.dart';
import 'profile_page.dart';
import 'login_page.dart';

class MainScreen extends StatefulWidget {
  final String userEmail;

  const MainScreen({super.key, required this.userEmail});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String? _userUID;

  @override
  void initState() {
    super.initState();
    _getUserUID();
  }

  Future<void> _getUserUID() async {
    final uid = await ApiService.getUserUID();
    setState(() => _userUID = uid);
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await ApiService.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            child: const Text('Ya'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Pass _userUID sebagai String? (nullable)
    final pages = <Widget>[
      HomeDashboardPage(userEmail: widget.userEmail, userUID: _userUID),
      const HistoryPage(),
      const NotificationPage(),
      ProfilePage(userEmail: widget.userEmail, userUID: _userUID),
    ];

    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: SafeArea(child: pages[_currentIndex]),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: const Color(0xFFFFFFFF),
          unselectedItemColor: const Color(0xFFFFFFFF).withOpacity(0.7),
          backgroundColor: const Color(0xFFD32F2F),
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() => _currentIndex = index);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications),
              label: 'Notifikasi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Akun',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboardPage extends StatefulWidget {
  final String userEmail;
  final String? userUID; // ✅ Ini nullable String?

  const HomeDashboardPage({
    super.key,
    required this.userEmail,
    required this.userUID,
  });

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  String? _name;
  String? _nim;
  String? _gedung;
  String? _kamar;
  String? _doorStatus = 'locked';
  String? _lastAccess = '-';
  bool _isLoadingProfile = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchDoorStatus();
  }

  /// ============================
  ///   AMBIL PROFILE DARI BACKEND
  /// ============================
  Future<void> _fetchProfile() async {
    if (widget.userUID == null) return;

    setState(() => _isLoadingProfile = true);

    try {
      final profile = await ApiService.getProfile(widget.userUID!);

      if (profile != null && mounted) {
        final profileData = profile['profile'] ?? {};
        setState(() {
          _name = profile['name'];
          _nim = profileData['nim'] ?? '-';
          _gedung = profileData['gedung'] ?? '-';
          _kamar = profileData['kamar'] ?? '-';
        });
      }
    } catch (e) {
      print('Error fetching profile: $e');
    } finally {
      if (mounted) setState(() => _isLoadingProfile = false);
    }
  }

  /// ============================
  ///   AMBIL STATUS PINTU
  /// ============================
  Future<void> _fetchDoorStatus() async {
    if (widget.userUID == null) return;

    try {
      final doorData = await ApiService.getDoorStatus(widget.userUID!);

      if (doorData != null && mounted) {
        setState(() {
          _doorStatus = doorData['status'] ?? 'locked';
          final lastUpdated = doorData['last_updated'];
          if (lastUpdated != null) {
            _lastAccess = _formatTime(lastUpdated);
          }
        });
      }
    } catch (e) {
      print('Error fetching door status: $e');
    }
  }

  /// Format timestamp to readable time
  String _formatTime(dynamic timestamp) {
    try {
      if (timestamp is String) {
        final dateTime = DateTime.parse(timestamp);
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      }
      return '-';
    } catch (e) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFD32F2F);

    final displayName = _name ?? '(Isi profil dulu di tab Akun)';
    final displayNim = _nim ?? '-';
    final displayGedung = _gedung ?? '-';
    final displayKamar = _kamar ?? '-';
    final doorStatusText = _doorStatus == 'locked' ? 'Terkunci' : 'Terbuka';
    final doorStatusColor = _doorStatus == 'locked' ? red : Colors.green;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER MERAH
            Container(
              width: double.infinity,
              height: 80,
              decoration: const BoxDecoration(
                color: red,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              alignment: Alignment.centerLeft,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  'Smart Dorm Lock',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // INFORMASI PENGGUNA + STATUS KUNCI
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama
                    _isLoadingProfile
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                    const SizedBox(height: 4),

                    // Email
                    Text(
                      widget.userEmail,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // NIM
                    Text(
                      'NIM: $displayNim',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    // Status Pintu
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Status Pintu Kamar : ',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text: doorStatusText,
                            style: TextStyle(
                              color: doorStatusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Gedung & Akses Terakhir
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Gedung'),
                            const SizedBox(height: 4),
                            Text(
                              '$displayGedung - Kamar $displayKamar',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Akses Terakhir'),
                            const SizedBox(height: 4),
                            Text(
                              _lastAccess ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // KAMERA REAL TIME
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Kamera Real Time',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Preview kamera di sini',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // FITUR APLIKASI
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Fitur Aplikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FeatureSquareButton(
                    icon: Icons.face,
                    label: 'Face Recognition',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FaceDetectionPage(),
                        ),
                      );
                    },
                  ),
                  FeatureSquareButton(
                    icon: Icons.fingerprint,
                    label: 'Fingerprint',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FingerprintDetectionPage(),
                        ),
                      );
                    },
                  ),
                  FeatureSquareButton(
                    icon: Icons.rss_feed,
                    label: 'RFID',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RfidDetectionPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class FeatureSquareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const FeatureSquareButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFD32F2F);

    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: red,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 90,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
