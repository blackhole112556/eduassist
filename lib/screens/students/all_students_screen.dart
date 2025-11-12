import 'package:almunazzem/screens/students/student_form_screen.dart';
import 'package:almunazzem/screens/students/student_profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';

class AllStudentsScreen extends StatefulWidget {
  const AllStudentsScreen({super.key});

  @override
  State<AllStudentsScreen> createState() => _AllStudentsScreenState();
}

class _AllStudentsScreenState extends State<AllStudentsScreen> with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  String _sortField = 'name';
  bool _sortDescending = false;
  String? _selectedGradeFilter;
  List<String> _availableGrades = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
    _fetchAvailableGrades();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- (كل الدوال المساعدة هنا) ---

  Future<void> _fetchAvailableGrades() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('students')
          .where('userId', isEqualTo: currentUserId)
          .get();

      final grades = <String>{};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (data.containsKey('grade') && data['grade'] != null) {
          grades.add(data['grade'] as String);
        }
      }

      if (mounted) {
        setState(() {
          _availableGrades = grades.toList()..sort();
        });
      }
    } catch (e) { /* ... */ }
  }

  Future<void> _deleteStudent(DocumentSnapshot studentDoc) async {
    try {
      final data = studentDoc.data() as Map<String, dynamic>;
      final groupId = data['groupId'];

      final batch = FirebaseFirestore.instance.batch();
      batch.delete(studentDoc.reference);

      if (groupId != null) {
        final groupDocRef = FirebaseFirestore.instance.collection('groups').doc(groupId);
        batch.update(groupDocRef, {'studentCount': FieldValue.increment(-1)});
      }

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الطالب بنجاح')),
        );
      }
    } catch (e) { /* ... */ }
  }

  void _navigateToEditScreen(DocumentSnapshot studentDoc) {
    final data = studentDoc.data() as Map<String, dynamic>;
    if (data['groupId'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خطأ: لا يمكن تعديل هذا الطالب (بيانات قديمة). قم بحذفه وإضافته مجدداً.')),
      );
      return;
    }

    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => StudentFormScreen(
        groupId: data['groupId'],
        studentDoc: studentDoc,
      ),
    ));
  }

  Future<bool> _showDeleteConfirmationDialog(BuildContext context, String studentName) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.deleteConfirmTitle),
          content: Text(l10n.deleteConfirmContent(studentName)),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelButton)),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.deleteButtonDelete),
            ),
          ],
        );
      },
    ) ?? false;
  }

  void _showFilterDialog() {
    // (ده لسه محتاج ترجمة)
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('فلترة حسب الصف'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _availableGrades.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return RadioListTile<String?>(
                    title: const Text('عرض الكل'),
                    value: null,
                    groupValue: _selectedGradeFilter,
                    onChanged: (value) {
                      setState(() { _selectedGradeFilter = value; });
                      Navigator.of(ctx).pop();
                    },
                  );
                }
                final grade = _availableGrades[index - 1];
                return RadioListTile<String?>(
                  title: Text(grade),
                  value: grade,
                  groupValue: _selectedGradeFilter,
                  onChanged: (value) {
                    setState(() { _selectedGradeFilter = value; });
                    Navigator.of(ctx).pop();
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToProfile(DocumentSnapshot studentDoc) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => StudentProfileScreen(studentDoc: studentDoc),
    ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // (تفعيل الـ KeepAlive)

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabAllStudents), // (ترجمة)
        actions: [
          IconButton(
            icon: Icon(
              _selectedGradeFilter == null
                  ? Icons.filter_list_off
                  : Icons.filter_list,
              color: _selectedGradeFilter == null ? Colors.grey : Colors.white,
            ),
            tooltip: 'فلترة حسب الصف', // (لسه هنترجمها)
            onPressed: _showFilterDialog,
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'فرز', // (لسه هنترجمها)
            onSelected: (String value) {
              setState(() {
                if (value == 'name_asc') {
                  _sortField = 'name';
                  _sortDescending = false;
                } else if (value == 'name_desc') {
                  _sortField = 'name';
                  _sortDescending = true;
                } else if (value == 'created_desc') {
                  _sortField = 'createdAt';
                  _sortDescending = true;
                } else if (value == 'created_asc') {
                  _sortField = 'createdAt';
                  _sortDescending = false;
                }
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              // (لسه هنترجم دول)
              const PopupMenuItem<String>(value: 'name_asc', child: Text('فرز أبجدي (أ - ي)')),
              const PopupMenuItem<String>(value: 'name_desc', child: Text('فرز أبجدي (ي - أ)')),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(value: 'created_desc', child: Text('الأحدث أولاً')),
              const PopupMenuItem<String>(value: 'created_asc', child: Text('الأقدم أولاً')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // (شريط البحث)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: l10n.groupsSearchHint, // (ترجمة)
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () { _searchController.clear(); },
                )
                    : null,
              ),
            ),
          ),

          // (قايمة الطلاب)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('students')
                  .where('userId', isEqualTo: currentUserId)
                  .orderBy(_sortField, descending: _sortDescending)
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  // (لسه هنترجم دي)
                  return const Center(child: Text('لا يوجد لديك أي طلاب بعد.'));
                }

                // (تطبيق الفلاتر)
                final students = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] as String).toLowerCase();
                  final grade = data['grade'] as String?;

                  final nameMatches = name.contains(_searchQuery.toLowerCase());
                  final gradeMatches = _selectedGradeFilter == null
                      || grade == _selectedGradeFilter;

                  return nameMatches && gradeMatches;
                }).toList();

                if (students.isEmpty) {
                  return Center(child: Text(l10n.studentsNoResults)); // (ترجمة)
                }

                return ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    final studentData = student.data() as Map<String, dynamic>;
                    final studentName = studentData['name'] ?? 'بلا اسم';

                    String subtitle = studentData['groupName'] ?? 'بلا مجموعة'; // (لسه هنترجمها)
                    if (studentData['academicLevel'] != null) {
                      subtitle += ' - ${studentData['academicLevel']}';
                    }

                    return Slidable(
                      key: Key(student.id),
                      startActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            autoClose: false,
                            onPressed: (ctx) async {
                              bool confirmed = await _showDeleteConfirmationDialog(context, studentName);
                              if (confirmed) {
                                _deleteStudent(student);
                              }
                              Slidable.of(ctx)?.close();
                            },
                            backgroundColor: Colors.red,
                            icon: Icons.delete,
                            label: l10n.deleteButtonDelete, // (ترجمة)
                          ),
                        ],
                      ),
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            autoClose: false,
                            onPressed: (ctx) {
                              _navigateToEditScreen(student);
                              Slidable.of(ctx)?.close();
                            },
                            backgroundColor: Colors.blue,
                            icon: Icons.edit,
                            label: l10n.editButton, // (ترجمة)
                          ),
                        ],
                      ),
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(studentName.isNotEmpty ? studentName[0] : '?'),
                          ),
                          title: Text(studentName),
                          subtitle: Text(subtitle),
                          onLongPress: () {
                            _navigateToEditScreen(student);
                          },
                          onTap: () {
                            _navigateToProfile(student);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}