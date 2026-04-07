import 'package:flutter/material.dart';
import '../services/api_services.dart';

class RfidDetectionPage extends StatefulWidget {
  const RfidDetectionPage({super.key});

  @override
  State<RfidDetectionPage> createState() => _RfidDetectionPageState();
}

class _RfidDetectionPageState extends State<RfidDetectionPage>
    with AutomaticKeepAliveClientMixin<RfidDetectionPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _tagIdController = TextEditingController();

  bool _isAddingDataset = false;
  bool _isActivatingScanner = false;

  late final String? _userUID;

  @override
  bool get wantKeepAlive => true;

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
    setState(() => _userUID = uid);
  }

  /// ============================
  ///   TAMBAH DATASET RFID KE BACKEND
  /// ============================
  Future<void> _addDataset() async {
    final name = _nameController.text.trim();
    final tagId = _tagIdController.text.trim();

    if (name.isEmpty || tagId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama dan Tag ID wajib diisi'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_userUID == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User tidak ditemukan. Silakan login kembali.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isAddingDataset = true);

    try {
      // Call API untuk add dataset
      final success = await ApiService.addDataset(
        uid: _userUID!,
        method: 'rfid',
        studentName: name,
        data: tagId, // Tag ID sebagai data
      );

      if (success && mounted) {
        _nameController.clear();
        _tagIdController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Dataset RFID berhasil disimpan ke backend'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAddingDataset = false);
    }
  }

  /// ============================
  ///   AKTIVASI SCANNER RFID
  /// ============================
  /// TODO: Integrate dengan RFID reader hardware
  Future<void> _activateRfidScanner() async {
    setState(() => _isActivatingScanner = true);

    try {
      // Simulasi scanning
      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📡 Mode scan RFID diaktifkan. Tempelkan kartu ke pembaca.'),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );

      // TODO: Uncomment ketika sudah integrate dengan RFID reader
      // final response = await http.get(
      //   Uri.parse('http://192.168.0.150/rfid/start-scan'),
      // );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isActivatingScanner = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tagIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    const red = Color(0xFFD32F2F);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Dataset RFID'),
        backgroundColor: red,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            // Title
            const Text(
              'Tambahkan Kartu RFID Mahasiswa',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Untuk sistem akses pintu kamar\ndan absensi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 28),

            // Info Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.teal[200]!,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.teal[700], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Setiap kartu RFID memiliki UID unik yang tertera pada kartu',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.teal[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Input Nama
            TextField(
              controller: _nameController,
              enabled: !_isAddingDataset,
              decoration: InputDecoration(
                labelText: 'Nama Mahasiswa',
                hintText: 'Masukkan nama lengkap',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Input Tag ID
            TextField(
              controller: _tagIdController,
              enabled: !_isAddingDataset,
              decoration: InputDecoration(
                labelText: 'Tag ID / UID Kartu RFID',
                hintText: 'Contoh: 45A2C1B9',
                prefixIcon: const Icon(Icons.credit_card),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                helperText: 'Biasanya tertera di belakang kartu atau diberikan oleh sistem',
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: 24),

            // RFID Reader Preview / Activation Area
            Text(
              'Pembaca RFID',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _isActivatingScanner ? null : _activateRfidScanner,
              child: Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.teal[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.teal[300]!,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _isActivatingScanner
                        ? const SizedBox(
                            width: 48,
                            height: 48,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.teal),
                            ),
                          )
                        : Icon(
                            Icons.rss_feed,
                            size: 80,
                            color: Colors.teal[400],
                          ),
                    const SizedBox(height: 16),
                    Text(
                      _isActivatingScanner
                          ? 'Mengaktifkan pembacaan...'
                          : 'Tap untuk Aktifkan Pembaca',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tempelkan kartu RFID ke pembaca',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 8,
                ),
                onPressed: _isAddingDataset ? null : _addDataset,
                child: _isAddingDataset
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Menyimpan Dataset...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : const Text(
                        'Tambah Dataset RFID',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
