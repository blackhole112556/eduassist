import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/locale_provider.dart';

class PaymentFormScreen extends StatefulWidget {
  final DocumentSnapshot? paymentDoc;

  const PaymentFormScreen({
    super.key,
    this.paymentDoc,
  });

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  List<DocumentSnapshot> _groups = [];
  List<DocumentSnapshot> _students = [];

  String? _selectedGroupId;
  String? _selectedStudentId;
  String? _selectedStudentName;

  bool _isLoadingGroups = true;
  bool _isLoadingStudents = false;

  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  bool get _isEditing => widget.paymentDoc != null;

  @override
  void initState() {
    super.initState();
    _fetchGroupsAndFillData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _fetchGroupsAndFillData() async {
    try {
      final groupsSnapshot = await FirebaseFirestore.instance
          .collection('groups')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('groupName')
          .get();

      if (!mounted) return;
      setState(() {
        _groups = groupsSnapshot.docs;
        _isLoadingGroups = false;
      });

      if (_isEditing) {
        final data = widget.paymentDoc!.data() as Map<String, dynamic>;

        _amountController.text = data['amount'].toString();
        _selectedDate = (data['paymentDate'] as Timestamp).toDate();
        _selectedGroupId = data['groupId'];
        _selectedStudentId = data['studentId'];
        _selectedStudentName = data['studentName'];

        if (_selectedGroupId != null) {
          await _fetchStudents(_selectedGroupId!);
        }
      }
    } catch (e) { /* ... */ }
  }

  Future<void> _fetchStudents(String groupId) async {
    setState(() {
      _isLoadingStudents = true;
      _students = [];

      bool isFirstLoadForEditing = _isEditing && _students.isEmpty;
      if (!isFirstLoadForEditing) {
        _selectedStudentId = null;
        _selectedStudentName = null;
      }
    });
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('students')
          .where('groupId', isEqualTo: groupId)
          .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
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

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _savePayment() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGroupId == null || _selectedStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorSelectGroupStudent)),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.paymentFormErrorAmount)),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final paymentData = {
        'amount': amount,
        'paymentDate': Timestamp.fromDate(_selectedDate),
        'groupId': _selectedGroupId,
        'studentId': _selectedStudentId,
        'studentName': _selectedStudentName,
        'userId': currentUserId,
      };

      if (_isEditing) {
        await widget.paymentDoc!.reference.update(paymentData);
      } else {
        paymentData['createdAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('payments').add(paymentData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.paymentFormSuccess),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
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
    final locale = Provider.of<LocaleProvider>(context).locale.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.paymentFormTitleEdit : l10n.paymentFormTitleAdd),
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
                    items: _groups.map((doc) {
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text((doc.data() as Map<String, dynamic>)['groupName']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() { _selectedGroupId = value; });
                        _fetchStudents(value);
                      }
                    },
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
                    items: _students.map((doc) {
                      final studentName = (doc.data() as Map<String, dynamic>)['name'];
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(studentName),
                      );
                    }).toList(),
                    onChanged: (value) {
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
                    validator: (val) => val == null ? l10n.gradeFormSelectStudentValidator : null,
                  ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: l10n.paymentFormAmountHint,
                    prefixIcon: const Icon(Icons.money),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) => val!.isEmpty ? l10n.paymentFormAmountValidator : null,
                ),

                const SizedBox(height: 24),

                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(l10n.paymentFormDateLabel),
                  subtitle: Text(DateFormat.yMMMEd(locale).format(_selectedDate)),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: _pickDate,
                ),

                const SizedBox(height: 32),

                if (_isSaving)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _savePayment,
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