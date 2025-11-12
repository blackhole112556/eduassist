import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart'; // (جديد)

class StudentFormScreen extends StatefulWidget {
  final String groupId;
  final DocumentSnapshot? studentDoc;

  const StudentFormScreen({
    super.key,
    required this.groupId,
    this.studentDoc,
  });

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _parentPhoneController = TextEditingController();

  bool _isLoading = false;
  bool get _isEditing => widget.studentDoc != null;

  final Map<String, List<String>> _stagesData = {
    'KG': ['KG 1', 'KG 2'],
    'ابتدائي': ['الأول الابتدائي', 'الثاني الابتدائي', 'الثالث الابتدائي', 'الرابع الابتدائي', 'الخامس الابتدائي', 'السادس الابتدائي'],
    'إعدادي': ['الأول الإعدادي', 'الثاني الإعدادي', 'الثالث الإعدادي'],
    'ثانوي': ['الأول الثانوي', 'الثاني الثانوي', 'الثالث الثانوي'],
  };

  String? _selectedStage;
  String? _selectedGrade;
  List<String> _availableGrades = [];

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  String? _selectedGroupName;

  @override
  void initState() {
    super.initState();
    _fetchGroupAndFillData();
  }

  Future<void> _fetchGroupAndFillData() async {
    try {
      final groupDoc = await FirebaseFirestore.instance.collection('groups').doc(widget.groupId).get();
      if (groupDoc.exists) {
        _selectedGroupName = (groupDoc.data() as Map<String, dynamic>)['groupName'];
      }
    } catch (e) { /* ... */ }

    if (_isEditing) {
      final data = widget.studentDoc!.data() as Map<String, dynamic>;
      _nameController.text = data['name'];
      _phoneController.text = data['phone'];
      _parentPhoneController.text = data['parentPhone'];

      _selectedStage = data['stage'];
      if (_selectedStage != null && _stagesData.containsKey(_selectedStage)) {
        _availableGrades = _stagesData[_selectedStage]!;
        _selectedGrade = data['grade'];
      }
      _selectedGroupName = data['groupName'] ?? _selectedGroupName;
    }
    if (mounted) setState(() {});
  }


  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _parentPhoneController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedStage == null || _selectedGrade == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.studentFormGradeValidator)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> studentData = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'parentPhone': _parentPhoneController.text.trim(),
        'stage': _selectedStage,
        'grade': _selectedGrade,
        'academicLevel': '$_selectedStage - $_selectedGrade',
        'groupName': _selectedGroupName,
        'userId': currentUserId,
      };

      if (_isEditing) {
        await widget.studentDoc!.reference.update(studentData);
      } else {
        studentData['createdAt'] = Timestamp.now();
        studentData['groupId'] = widget.groupId;

        final batch = FirebaseFirestore.instance.batch();
        final studentDocRef = FirebaseFirestore.instance.collection('students').doc();
        batch.set(studentDocRef, studentData);

        final groupDocRef = FirebaseFirestore.instance.collection('groups').doc(widget.groupId);
        batch.update(groupDocRef, {'studentCount': FieldValue.increment(1)});

        await batch.commit();
      }

      if (mounted) {
        Navigator.of(context).pop();
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.errorSaving))
        );
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // (هنجيب الترجمة)

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.studentFormTitleEdit : l10n.studentFormTitleAdd), // (ترجمة)
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                if (_selectedGroupName != null)
                  Chip(
                    label: Text(l10n.studentFormGroupLabel(_selectedGroupName!)), // (ترجمة)
                    avatar: const Icon(Icons.group_work),
                  ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.studentFormNameHint), // (ترجمة)
                  validator: (val) => val!.isEmpty ? l10n.studentFormNameValidator : null, // (ترجمة)
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(labelText: l10n.studentFormPhoneHint), // (ترجمة)
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _parentPhoneController,
                  decoration: InputDecoration(labelText: l10n.studentFormParentPhoneHint), // (ترجمة)
                  keyboardType: TextInputType.phone,
                  validator: (val) => val!.isEmpty ? l10n.studentFormParentPhoneValidator : null, // (ترجمة)
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedStage,
                  hint: Text(l10n.studentFormStageHint), // (ترجمة)
                  items: _stagesData.keys.map((String stage) {
                    return DropdownMenuItem<String>(
                      value: stage,
                      child: Text(stage),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedStage = newValue;
                      _selectedGrade = null;
                      _availableGrades = _stagesData[newValue] ?? [];
                    });
                  },
                  validator: (value) => value == null ? l10n.studentFormStageValidator : null, // (ترجمة)
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedGrade,
                  hint: Text(l10n.studentFormGradeHint), // (ترجمة)
                  items: _availableGrades.map((String grade) {
                    return DropdownMenuItem<String>(
                      value: grade,
                      child: Text(grade),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedGrade = newValue;
                    });
                  },
                  validator: (value) => value == null ? l10n.studentFormGradeValidator : null, // (ترجمة)
                ),

                const SizedBox(height: 32),
                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(_isEditing ? l10n.editSaveButton : l10n.saveButton), // (ترجمة)
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}