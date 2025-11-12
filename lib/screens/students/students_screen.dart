import 'package:almunazzem/screens/students/student_form_screen.dart';
import 'package:almunazzem/screens/students/student_profile_screen.dart'; // 1. استيراد الملف
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class StudentsScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const StudentsScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  // متغيرات الفرز والفلترة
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

  Future<void> _fetchAvailableGrades() async { /* ... (زي ما هي) ... */ }
  Future<void> _deleteStudent(DocumentSnapshot studentDoc) async { /* ... (زي ما هي) ... */ }
  void _navigateToEditScreen(DocumentSnapshot studentDoc) { /* ... (زي ما هي) ... */ }
  Future<bool> _showDeleteConfirmationDialog(BuildContext context, String studentName) async { /* ... (زي ما هي) ... */ return false; }
  void _showFilterDialog() { /* ... (زي ما هي) ... */ }


  // --- 2. (جديد) دي الدالة اللي كانت ناقصة ---
  void _navigateToProfile(DocumentSnapshot studentDoc) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => StudentProfileScreen(studentDoc: studentDoc),
    ));
  }
  // --- (نهاية الدالة) ---


  @override
  Widget build(BuildContext context) {
    super.build(context); // (عشان الـ KeepAlive يشتغل)
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.groupName),
        actions: [
          IconButton(
            icon: Icon(
              _selectedGradeFilter == null
                  ? Icons.filter_list_off
                  : Icons.filter_list,
              color: _selectedGradeFilter == null ? Colors.grey : Colors.white,
            ),
            onPressed: _showFilterDialog,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'بحث بالاسم...',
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
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('students')
                  .where('groupId', isEqualTo: widget.groupId)
                  .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                  .orderBy(_sortField, descending: _sortDescending)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('لا يوجد طلاب في هذه المجموعة.'));
                }

                final students = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] as String).toLowerCase();
                  final grade = data['grade'] as String?;

                  final nameMatches = name.contains(_searchQuery.toLowerCase());
                  final gradeMatches = _selectedGradeFilter == null || grade == _selectedGradeFilter;

                  return nameMatches && gradeMatches;
                }).toList();

                if (students.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج مطابقة للبحث/الفلتر'));
                }

                return ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final studentDoc = students[index];
                    final studentData = studentDoc.data() as Map<String, dynamic>;
                    final studentName = studentData['name'] ?? 'بلا اسم';

                    return Slidable(
                      key: Key(studentDoc.id),
                      startActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            autoClose: false,
                            onPressed: (ctx) async {
                              bool confirmed = await _showDeleteConfirmationDialog(context, studentName);
                              if (confirmed) {
                                _deleteStudent(studentDoc);
                              }
                              Slidable.of(ctx)?.close();
                            },
                            backgroundColor: Colors.red,
                            icon: Icons.delete,
                            label: 'حذف',
                          ),
                        ],
                      ),
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            autoClose: false,
                            onPressed: (ctx) {
                              _navigateToEditScreen(studentDoc);
                              Slidable.of(ctx)?.close();
                            },
                            backgroundColor: Colors.blue,
                            icon: Icons.edit,
                            label: 'تعديل',
                          ),
                        ],
                      ),

                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(child: Text(studentName.isNotEmpty ? studentName[0] : '?')),
                          title: Text(studentName),
                          subtitle: Text(studentData['academicLevel'] ?? '...'),
                          onLongPress: () {
                            _navigateToEditScreen(studentDoc);
                          },

                          // --- 3. (تعديل) تفعيل الـ onTap ---
                          onTap: () {
                            _navigateToProfile(studentDoc); // (افتح الملف الشخصي)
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => StudentFormScreen(groupId: widget.groupId),
            ),
          );
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}