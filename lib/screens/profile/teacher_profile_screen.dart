import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart'; // (جديد)

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  late DocumentReference _userDocRef;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUserId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final Map<String, dynamic> dataToSave = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
      };

      await _userDocRef.update(dataToSave);
      await FirebaseAuth.instance.currentUser?.updateDisplayName(_nameController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.teacherProfileSaveSuccess), backgroundColor: Colors.green),
        );
        setState(() {
          _isEditing = false;
          _isSaving = false;
        });
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
        );
        setState(() => _isSaving = false);
      }
    }
  }

  void _startEditing(Map<String, dynamic> data) {
    _nameController.text = data['name'] ?? '';
    _phoneController.text = data['phone'] ?? '';
    _bioController.text = data['bio'] ?? '';

    setState(() {
      _isEditing = true;
    });
  }


  @override
  Widget build(BuildContext context) {
    final primaryColor = Provider.of<ThemeProvider>(context).primaryColor;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.teacherProfileEditTitle : l10n.teacherProfileTitle),
        actions: [
          if (!_isEditing)
            StreamBuilder<DocumentSnapshot>(
                stream: _userDocRef.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox();
                  final userData = snapshot.data!.data() as Map<String, dynamic>;
                  return IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l10n.teacherProfileEditTooltip,
                    onPressed: () => _startEditing(userData),
                  );
                }
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _isEditing = false),
            ),
        ],
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: _userDocRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            // (تأكيد إنشاء الملف لو مش موجود)
            _userDocRef.set({
              'name': FirebaseAuth.instance.currentUser?.displayName ?? 'مستخدم جديد',
              'email': FirebaseAuth.instance.currentUser?.email ?? '',
              'createdAt': Timestamp.now(),
              'userId': currentUserId,
            }, SetOptions(merge: true));
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;

          return _isEditing
              ? _buildEditForm(context, l10n)
              : _buildProfileView(context, userData, primaryColor, l10n);
        },
      ),
    );
  }

  // --- 1. واجهة "العرض" (مترجمة) ---
  Widget _buildProfileView(BuildContext context, Map<String, dynamic> data, Color primaryColor, AppLocalizations l10n) {
    final name = data['name'] ?? '...';
    String initial = (name.isNotEmpty) ? name[0].toUpperCase() : '?';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Text(
                initial,
                style: TextStyle(fontSize: 60, color: primaryColor)
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryColor),
          ),
          const SizedBox(height: 8),
          Text(
            FirebaseAuth.instance.currentUser?.email ?? '...',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const Divider(height: 48),

          _InfoTile(
            icon: Icons.phone_outlined,
            title: l10n.teacherProfilePhone, // (ترجمة)
            value: data['phone'],
            l10n: l10n,
          ),
          _InfoTile(
            icon: Icons.business_center_outlined,
            title: l10n.teacherProfileBio, // (ترجمة)
            value: data['bio'],
            l10n: l10n,
          ),
        ],
      ),
    );
  }

  // --- 2. واجهة "التعديل" (مترجمة) ---
  Widget _buildEditForm(BuildContext context, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.nameHint, border: const OutlineInputBorder()),
              validator: (val) => val!.isEmpty ? l10n.studentFormNameValidator : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(labelText: l10n.teacherProfilePhone, border: const OutlineInputBorder()),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bioController,
              decoration: InputDecoration(labelText: l10n.teacherProfileBio, hintText: l10n.teacherProfileBioHint, border: const OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            if (_isSaving)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(l10n.editSaveButton),
              ),
          ],
        ),
      ),
    );
  }
}

// (Widget مساعد لشاشة "العرض" - مترجم)
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final AppLocalizations l10n;

  const _InfoTile({required this.icon, required this.title, this.value, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final bool hasValue = (value != null && value!.isNotEmpty);
    return ListTile(
      leading: Icon(icon, color: Colors.grey[500]),
      title: Text(title),
      subtitle: Text(
        hasValue ? value! : l10n.teacherProfileInfoNotSet, // (ترجمة)
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: hasValue ? null : Colors.grey,
        ),
      ),
    );
  }
}