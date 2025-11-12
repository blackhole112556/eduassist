import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';

class GradeFormScreen extends StatefulWidget {
  final DocumentSnapshot? gradeDoc;
  final String? initialGroupId;
  final String? initialStudentId;

  const GradeFormScreen({
    super.key,
    this.gradeDoc,
    this.initialGroupId,
    this.initialStudentId,
  });

  @override
  State<GradeFormScreen> createState() => _GradeFormScreenState();
}

class _GradeFormScreenState extends State<GradeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _testNameController = TextEditingController();
  final _gradeController = TextEditingController();
  final _totalGradeController = TextEditingController();

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  List<DocumentSnapshot> _groups = [];
  List<DocumentSnapshot> _students = [];
  String? _selectedGroupId;
  String? _selectedStudentId;
  String? _selectedStudentName;

  bool _isLoadingGroups = true;
  bool _isLoadingStudents = false;
  bool _isSaving = false;
  String _esteem = '';

  bool get _isEditing => widget.gradeDoc != null;

  late AppLocalizations _l10n;
  @override
  void didChangeDependencies() {
    _l10n = AppLocalizations.of(context)!;
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    _fetchGroupsAndFillData();
    _gradeController.addListener(_calculateEsteem);
    _totalGradeController.addListener(_calculateEsteem);
  }

  @override
  void dispose() {
    _testNameController.dispose();
    _gradeController.removeListener(_calculateEsteem);
    _gradeController.dispose();
    _totalGradeController.removeListener(_calculateEsteem);
    _totalGradeController.dispose();

    // --- (الـتـصـلـيـح هـنـا) ---
    // (ده السطر اللي كان ناقص)
    super.dispose();
    // --- (نهاية التصليح) ---
  }

  Future<void> _fetchGroupsAndFillData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('groups')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('groupName')
          .get();
      if (mounted) {
        setState(() {
          _groups = snapshot.docs;
          _isLoadingGroups = false;
        });
      }

      if (_isEditing) {
        final data = widget.gradeDoc!.data() as Map<String, dynamic>;
        _testNameController.text = data['testName'];
        _gradeController.text = data['grade'].toString();
        _totalGradeController.text = data['totalGrade'].toString();
        _esteem = data['esteem'];
        _selectedGroupId = data['groupId'];
        _selectedStudentId = data['studentId'];
        _selectedStudentName = data['studentName'];

        if (_selectedGroupId != null) {
          await _fetchStudents(_selectedGroupId!, fillStudent: true);
        }
      }
      else if (widget.initialGroupId != null) {
        _selectedGroupId = widget.initialGroupId;
        await _fetchStudents(_selectedGroupId!, fillStudent: (widget.initialStudentId != null));
        _selectedStudentId = widget.initialStudentId;
      }

    } catch (e) { /* ... */ }
  }

  void _calculateEsteem() {
    final double? grade = double.tryParse(_gradeController.text);
    final double? total = double.tryParse(_totalGradeController.text);
    String newEsteem = '';

    if (grade != null && total != null && total > 0) {
      if (grade > total) {
        newEsteem = _l10n.gradeFormEsteemError;
      } else {
        final double percentage = (grade / total) * 100;
        if (percentage >= 90) newEsteem = _l10n.gradeFormEsteemExcellent;
        else if (percentage >= 80) newEsteem = _l10n.gradeFormEsteemVeryGood;
        else if (percentage >= 65) newEsteem = _l10n.gradeFormEsteemGood;
        else if (percentage >= 50) newEsteem = _l10n.gradeFormEsteemPass;
        else newEsteem = _l10n.gradeFormEsteemWeak;
      }
    }

    if (mounted && newEsteem != _esteem) {
      setState(() {
        _esteem = newEsteem;
      });
    }
  }

  Future<void> _fetchStudents(String groupId, {bool fillStudent = false}) async {
    setState(() {
      _isLoadingStudents = true;
      _students = [];
      if (!fillStudent) {
        _selectedStudentId = null;
        _selectedStudentName = null;
      }
    });
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('students')
          .where('groupId', isEqualTo: groupId)
          .where('userId', isEqualTo: currentUserId)
          .orderBy('name')
          .get();
      if (mounted) {
        setState(() {
          _students = snapshot.docs;
          _isLoadingStudents = false;
        });
      }
    } catch (e) { /* ... */ }
  }

  Future<void> _saveGrade() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGroupId == null || _selectedStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorSelectGroupStudent)),
      );
      return;
    }

    final double? grade = double.tryParse(_gradeController.text);
    final double? total = double.tryParse(_totalGradeController.text);

    if (grade == null || total == null || total <= 0 || grade > total) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.gradeFormErrorInvalid)),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final gradeData = {
        'testName': _testNameController.text.trim(),
        'grade': grade,
        'totalGrade': total,
        'esteem': _esteem,
        'groupId': _selectedGroupId,
        'studentId': _selectedStudentId,
        'studentName': _selectedStudentName,
        'userId': currentUserId,
      };

      if (_isEditing) {
        await widget.gradeDoc!.reference.update(gradeData);
      } else {
        gradeData['gradeDate'] = Timestamp.now();
        await FirebaseFirestore.instance.collection('grades').add(gradeData);
      }

      if (mounted) {
        if (_isEditing) {
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.gradeFormSuccess),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {
            _testNameController.clear();
            _gradeController.clear();
            _totalGradeController.clear();
            _esteem = '';
            _isSaving = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
        );
      }
      setState(() => _isSaving = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.gradeFormTitleEdit : l10n.gradeFormTitleAdd),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                if (_isLoadingGroups)
                  const Center(child: CircularProgressIndicator())
                else
                  DropdownButtonFormField<String>(
                    value: _selectedGroupId,
                    hint: Text(l10n.gradeFormSelectGroupHint),
                    isExpanded: true,
                    onChanged: _isEditing ? null : (value) {
                      if (value != null) {
                        setState(() { _selectedGroupId = value; });
                        _fetchStudents(value);
                      }
                    },
                    items: _groups.map((doc) {
                      final groupName = (doc.data() as Map<String, dynamic>)['groupName'] ?? '...';
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(groupName, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    validator: (val) => val == null ? l10n.gradeFormSelectGroupValidator : null,
                  ),
                const SizedBox(height: 24),
                if (_isLoadingStudents)
                  const Center(child: CircularProgressIndicator())
                else
                  DropdownButtonFormField<String>(
                    value: _selectedStudentId,
                    hint: Text(l10n.gradeFormSelectStudentHint),
                    isExpanded: true,
                    onChanged: _isEditing ? null : (value) {
                      if (value != null) {
                        final selectedName = (_students
                            .firstWhere((doc) => doc.id == value)
                            .data() as Map<String, dynamic>)['name'];
                        setState(() {
                          _selectedStudentId = value;
                          _selectedStudentName = selectedName;
                        });
                      }
                    },
                    items: _students.map((doc) {
                      final studentName = (doc.data() as Map<String, dynamic>)['name'];
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(studentName),
                      );
                    }).toList(),
                    validator: (val) => val == null ? l10n.gradeFormSelectStudentValidator : null,
                  ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _testNameController,
                  decoration: InputDecoration(labelText: l10n.gradeFormTestNameHint),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _gradeController,
                        decoration: InputDecoration(labelText: l10n.gradeFormStudentGradeHint),
                        keyboardType: TextInputType.number,
                        validator: (val) => val!.isEmpty ? l10n.gradeFormStudentGradeValidator : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _totalGradeController,
                        decoration: InputDecoration(labelText: l10n.gradeFormTotalGradeHint),
                        keyboardType: TextInputType.number,
                        validator: (val) => val!.isEmpty ? l10n.gradeFormTotalGradeValidator : null,
                      ),
                    ),
                  ],
                ),

                if (_esteem.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: Chip(
                      label: Text(
                        l10n.gradeFormEsteemLabel(_esteem),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: _esteem == l10n.gradeFormEsteemError ? Colors.red[100] : Colors.blue[100],
                      avatar: Icon(
                        _esteem == l10n.gradeFormEsteemError ? Icons.error_outline : Icons.star_border,
                        color: _esteem == l10n.gradeFormEsteemError ? Colors.red : Colors.blue,
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                if (_isSaving)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _saveGrade,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(_isEditing ? l10n.editSaveButton : l10n.saveButton),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}