import 'package:flutter/material.dart';
import '../services/api_services.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final String userEmail;
  final String? userUID;

  const ProfilePage({
    super.key,
    required this.userEmail,
    required this.userUID,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _gedungController = TextEditingController();
  final TextEditingController _kamarController = TextEditingController();
  final TextEditingController _prodiController = TextEditingController();
  final TextEditingController _fakultasController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _gedungController.dispose();
    _kamarController.dispose();
    _prodiController.dispose();
    _fakultasController.dispose();
    super.dispose();
  }

  /// ============================
  ///   AMBIL PROFILE DARI BACKEND
  /// ============================
  Future<void> _loadProfile() async {
    // FIX: Gunakan widget.userUID bukan userUID
    if (widget.userUID == null) return;

    setState(() => _isLoading = true);

    try {
      final profile = await ApiService.getProfile(widget.userUID!);

      if (profile != null && mounted) {
        final profileData = profile['profile'] ?? {};

        setState(() {
          _nameController.text = profile['name'] ?? '';
          _nimController.text = profileData['nim'] ?? '';
          _gedungController.text = profileData['gedung'] ?? '';
          _kamarController.text = profileData['kamar'] ?? '';
          _prodiController.text = profileData['prodi'] ?? '';
          _fakultasController.text = profileData['fakultas'] ?? '';
          _isEditing = false;
        });
      }
    } catch (e) {
      print('Error loading profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// ============================
  ///   SIMPAN PROFILE KE BACKEND
  /// ============================
  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // FIX: Gunakan widget.userUID bukan userUID
    if (widget.userUID == null) return;

    setState(() => _isSaving = true);

    try {
      final success = await ApiService.updateProfile(
        uid: widget.userUID!,
        name: _nameController.text.trim(),
        profile: {
          'nim': _nimController.text.trim(),
          'gedung': _gedungController.text.trim(),
          'kamar': _kamarController.text.trim(),
          'prodi': _prodiController.text.trim(),
          'fakultas': _fakultasController.text.trim(),
          'noHp': '',
        },
      );

      if (success && mounted) {
        setState(() => _isEditing = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Profil berhasil disimpan'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// ============================
  ///   LOGOUT USER
  /// ============================
  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await ApiService.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );
  }

  void _switchToEdit() {
    setState(() => _isEditing = true);
  }

  void _cancelEdit() {
    _loadProfile();
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFD32F2F);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: red,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _switchToEdit,
              tooltip: 'Edit profil',
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _cancelEdit,
              tooltip: 'Batal',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: red.withOpacity(0.2),
              child: const Icon(
                Icons.person,
                size: 50,
                color: red,
              ),
            ),
            const SizedBox(height: 12),

            // FIX: Gunakan widget.userEmail bukan userEmail
            Text(
              widget.userEmail,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),

            _isEditing ? _buildEditForm(red) : _buildReadOnlyView(),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditForm(Color red) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _ProfileField(
            label: 'Nama Lengkap',
            controller: _nameController,
            enabled: true,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
          ),
          _ProfileField(
            label: 'NIM',
            controller: _nimController,
            enabled: true,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'NIM wajib diisi' : null,
          ),
          Row(
            children: [
              Expanded(
                child: _ProfileField(
                  label: 'Gedung Asrama',
                  controller: _gedungController,
                  enabled: true,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Gedung wajib diisi'
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileField(
                  label: 'No. Kamar',
                  controller: _kamarController,
                  enabled: true,
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'No. kamar wajib diisi'
                      : null,
                ),
              ),
            ],
          ),
          _ProfileField(
            label: 'Program Studi',
            controller: _prodiController,
            enabled: true,
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Prodi wajib diisi'
                : null,
          ),
          _ProfileField(
            label: 'Fakultas',
            controller: _fakultasController,
            enabled: true,
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Fakultas wajib diisi'
                : null,
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isSaving ? null : _saveProfile,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Simpan Profil',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoCard(
          icon: Icons.badge,
          title: 'Nama Lengkap',
          value: _nameController.text.isEmpty
              ? '(belum diisi)'
              : _nameController.text,
        ),
        _InfoCard(
          icon: Icons.confirmation_number,
          title: 'NIM',
          value: _nimController.text.isEmpty ? '(belum diisi)' : _nimController.text,
        ),
        _InfoCard(
          icon: Icons.home,
          title: 'Gedung / Kamar',
          value: _gedungController.text.isEmpty
              ? '(belum diisi)'
              : '${_gedungController.text} - Kamar ${_kamarController.text}',
        ),
        _InfoCard(
          icon: Icons.school,
          title: 'Program Studi',
          value: _prodiController.text.isEmpty
              ? '(belum diisi)'
              : _prodiController.text,
        ),
        _InfoCard(
          icon: Icons.account_balance,
          title: 'Fakultas',
          value: _fakultasController.text.isEmpty
              ? '(belum diisi)'
              : _fakultasController.text,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue[200]!, width: 1),
          ),
          child: Row(
            children: [
              Icon(Icons.info, color: Colors.blue[700], size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tekan ikon pensil di kanan atas untuk mengubah data',
                  style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _ProfileField({
    required this.label,
    required this.controller,
    required this.enabled,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        validator: validator,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFD32F2F)),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
