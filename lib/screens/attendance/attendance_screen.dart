import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart'; // (جديد)

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  List<DocumentSnapshot> _groups = [];
  List<DocumentSnapshot> _students = [];
  String? _selectedGroupId;
  Map<String, String> _attendanceStatus = {};

  bool _isLoadingGroups = true;
  bool _isLoadingStudents = false;
  bool _isSaving = false;

  final String _todayString = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _fetchGroups();
  }

  Future<void> _fetchGroups() async {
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
    } catch (e) { /* ... */ }
  }

  Future<void> _fetchStudentsAndAttendance(String groupId) async {
    setState(() {
      _isLoadingStudents = true;
      _students = [];
      _attendanceStatus = {};
    });

    try {
      final studentsSnapshot = await FirebaseFirestore.instance
          .collection('students')
          .where('groupId', isEqualTo: groupId)
          .where('userId', isEqualTo: currentUserId)
          .orderBy('name')
          .get();

      if (!mounted) return;

      final tempStudents = studentsSnapshot.docs;
      final tempStatus = <String, String>{};
      final attendanceDocId = '${groupId}_$_todayString';

      final attendanceDoc = await FirebaseFirestore.instance
          .collection('attendance')
          .doc(attendanceDocId)
          .get();

      if (attendanceDoc.exists) {
        final data = attendanceDoc.data()!['status'] as Map<String, dynamic>;
        for (var student in tempStudents) {
          tempStatus[student.id] = data[student.id] ?? 'absent';
        }
      } else {
        for (var student in tempStudents) {
          tempStatus[student.id] = 'absent';
        }
      }

      setState(() {
        _students = tempStudents;
        _attendanceStatus = tempStatus;
        _isLoadingStudents = false;
      });

    } catch (e) {
      if(mounted) {
        setState(() => _isLoadingStudents = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _saveAttendance() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedGroupId == null) return;

    setState(() => _isSaving = true);

    try {
      final attendanceDocId = '${_selectedGroupId!}_$_todayString';
      final dataToSave = {
        'date': Timestamp.now(),
        'groupId': _selectedGroupId,
        'userId': currentUserId,
        'status': _attendanceStatus,
      };

      await FirebaseFirestore.instance
          .collection('attendance')
          .doc(attendanceDocId)
          .set(dataToSave);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.attendanceSaveSuccess), // (ترجمة)
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
        );
      }
    }

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // (هنجيب الترجمة)

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendanceTitle), // (ترجمة)
        actions: [
          if (_students.isNotEmpty && !_isSaving)
            IconButton(
              tooltip: l10n.attendanceSaveTooltip, // (ترجمة)
              icon: const Icon(Icons.save_outlined),
              onPressed: _saveAttendance,
            ),
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)),
            )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _isLoadingGroups
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<String>(
              value: _selectedGroupId,
              hint: Text(l10n.attendanceSelectGroup), // (ترجمة)
              isExpanded: true,
              items: _groups.map((doc) {
                return DropdownMenuItem<String>(
                  value: doc.id,
                  child: Text((doc.data() as Map<String, dynamic>)['groupName']),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedGroupId = value;
                  });
                  _fetchStudentsAndAttendance(value);
                }
              },
            ),
          ),

          if (_isLoadingStudents)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_students.isEmpty && _selectedGroupId != null)
            Expanded(child: Center(child: Text(l10n.attendanceNoStudents))) // (ترجمة)
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: _students.length,
                itemBuilder: (context, index) {
                  final student = _students[index];
                  final studentName = (student.data() as Map<String, dynamic>)['name'];
                  final currentStatus = _attendanceStatus[student.id] ?? 'absent';

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            studentName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              // (ترجمة الأزرار)
                              segments: [
                                ButtonSegment<String>(
                                  value: 'present',
                                  label: Text(l10n.attendancePresent),
                                ),
                                ButtonSegment<String>(
                                  value: 'absent',
                                  label: Text(l10n.attendanceAbsent),
                                ),
                                ButtonSegment<String>(
                                  value: 'late',
                                  label: Text(l10n.attendanceLate),
                                ),
                                ButtonSegment<String>(
                                  value: 'excused',
                                  label: Text(l10n.attendanceExcused),
                                ),
                              ],
                              selected: {currentStatus},
                              onSelectionChanged: (Set<String> newSelection) {
                                setState(() {
                                  _attendanceStatus[student.id] = newSelection.first;
                                });
                              },
                              style: ButtonStyle(
                                padding: MaterialStateProperty.all(
                                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
                                ),
                                foregroundColor: MaterialStateProperty.resolveWith<Color?>(
                                      (states) {
                                    if (states.contains(MaterialState.selected)) {
                                      if (currentStatus == 'present') return Colors.green[700];
                                      if (currentStatus == 'absent') return Colors.red[700];
                                      if (currentStatus == 'late') return Colors.orange[700];
                                      if (currentStatus == 'excused') return Colors.blue[700];
                                    }
                                    return Colors.grey[700];
                                  },
                                ),
                                backgroundColor: MaterialStateProperty.resolveWith<Color?>(
                                      (states) {
                                    if (states.contains(MaterialState.selected)) {
                                      if (currentStatus == 'present') return Colors.green[100];
                                      if (currentStatus == 'absent') return Colors.red[100];
                                      if (currentStatus == 'late') return Colors.orange[100];
                                      if (currentStatus == 'excused') return Colors.blue[100];
                                    }
                                    return Colors.white;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}