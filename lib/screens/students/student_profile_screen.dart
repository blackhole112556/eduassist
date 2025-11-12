import 'package:almunazzem/screens/students/student_form_screen.dart';
import 'package:almunazzem/screens/grades/grade_form_screen.dart';
import 'package:almunazzem/screens/financials/payment_form_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';

class StudentProfileScreen extends StatefulWidget {
  final DocumentSnapshot studentDoc;

  const StudentProfileScreen({super.key, required this.studentDoc});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> with SingleTickerProviderStateMixin {

  late TabController _tabController;
  late Map<String, dynamic> _studentData;
  late String _studentId;
  String? _groupId;
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _studentData = widget.studentDoc.data() as Map<String, dynamic>;
    _studentId = widget.studentDoc.id;
    _groupId = _studentData['groupId'];
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- (دوال الاتصال) ---

  Future<void> _launchPhone(String phoneNumber, BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    if (phoneNumber.isEmpty) return;
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorCannotCall)),
      );
    }
  }

  // --- (الـتـصـلـيـح هـنـا) ---
  Future<void> _launchWhatsApp(String phoneNumber, BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    if (phoneNumber.isEmpty) return;

    // 1. (جديد) ننضف الرقم من "كل" حاجة مش رقم (بما فيها الحروف المخفية)
    // (ده هيشيل المسافات والشرط والأقواس والحروف المخفية)
    String cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // 2. هندسة كود الدولة
    if (cleanedNumber.startsWith('01')) {
      // (رقم مصري محلي)
      cleanedNumber = '20${cleanedNumber.substring(1)}'; // (هنحول 01 لـ 201)
    }
    else if (cleanedNumber.startsWith('002')) {
      // (رقم بكود دولة 00)
      cleanedNumber = cleanedNumber.substring(2); // (هنشيل الـ 00)
    }
    else if (cleanedNumber.startsWith('+')) {
      // (رقم بكود دولة +)
      cleanedNumber = cleanedNumber.substring(1); // (هنشيل الـ +)
    }
    // (لو الرقم 201... أو 966... هيفضل زي ما هو، وده صح)

    final uri = Uri.parse('https://wa.me/$cleanedNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorCannotOpenWhatsApp)),
      );
    }
  }
  // --- (نهاية التصليح) ---

  void _navigateToEditStudent() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => StudentFormScreen(
        groupId: _studentData['groupId'],
        studentDoc: widget.studentDoc,
      ),
    ));
  }

  void _navigateToEditGrade(DocumentSnapshot gradeDoc) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => GradeFormScreen(gradeDoc: gradeDoc),
    ));
  }

  void _navigateToEditPayment(DocumentSnapshot paymentDoc) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => PaymentFormScreen(paymentDoc: paymentDoc),
    ));
  }

  Future<bool> _showDeleteConfirmation(BuildContext context, String title) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmContent(title)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancelButton)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteButtonDelete),
          ),
        ],
      ),
    ) ?? false;
  }


  @override
  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context)!;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {

        return Scaffold(
          appBar: AppBar(
            title: Text(_studentData['name'] ?? l10n.studentProfileTitle),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.studentProfileEdit,
                onPressed: _navigateToEditStudent,
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: [
                Tab(text: l10n.profileTabInfo, icon: Icon(Icons.person_outline)),
                Tab(text: l10n.profileTabGrades, icon: Icon(Icons.star_border)),
                Tab(text: l10n.profileTabPayments, icon: Icon(Icons.monetization_on_outlined)),
                Tab(text: l10n.profileTabAttendance, icon: Icon(Icons.check_circle_outline)),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(context, _studentData, themeProvider.primaryColor, l10n),
              _buildGradesList(_studentId, l10n),
              _buildPaymentsList(_studentId, l10n),
              _buildAttendanceList(_studentId, _groupId, l10n),
            ],
          ),
        );
      },
    );
  }

  // (تاب البيانات - الأشيك)
  Widget _buildInfoTab(BuildContext context, Map<String, dynamic> data, Color primaryColor, AppLocalizations l10n) {
    String initial = (data['name'] != null && data['name'].isNotEmpty) ? data['name'][0] : '?';

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: primaryColor,
                child: Text(
                  initial.toUpperCase(),
                  style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data['name'] ?? '...',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Card(
          elevation: 1.0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              _buildInfoTile(context, l10n, icon: Icons.group_work_outlined, title: l10n.infoGroup, value: data['groupName']),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildInfoTile(context, l10n, icon: Icons.school_outlined, title: l10n.infoLevel, value: data['academicLevel']),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 1.0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              _buildInfoTile(
                context, l10n,
                icon: Icons.phone_in_talk_outlined,
                title: l10n.infoParentPhone,
                value: data['parentPhone'],
                isPhone: true,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildInfoTile(
                context, l10n,
                icon: Icons.phone_android_outlined,
                title: l10n.infoStudentPhone,
                value: data['phone'],
                isPhone: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // (Widget مساعد للكارت الأشيك)
  Widget _buildInfoTile(BuildContext context, AppLocalizations l10n, {required IconData icon, required String title, String? value, bool isPhone = false}) {
    final bool hasValue = (value != null && value.isNotEmpty);
    return ListTile(
      dense: true,
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(
        hasValue ? value : l10n.infoNoValue,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: hasValue ? Theme.of(context).textTheme.bodyLarge?.color : Colors.grey,
        ),
      ),
      trailing: (isPhone && hasValue)
          ? Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.call_outlined, color: Colors.green),
            tooltip: l10n.contactCall,
            onPressed: () => _launchPhone(value!, context),
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.green),
            tooltip: l10n.contactWhatsApp,
            onPressed: () => _launchWhatsApp(value!, context),
          ),
        ],
      )
          : null,
    );
  }


  // (قايمة الدرجات - مع السحب)
  Widget _buildGradesList(String studentId, AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('grades')
          .where('studentId', isEqualTo: studentId)
          .orderBy('gradeDate', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text(l10n.gradesNoGrades));
        }
        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final date = (data['gradeDate'] as Timestamp).toDate();
            final title = data['testName'].isEmpty ? l10n.test : data['testName'];

            return Slidable(
              key: Key(doc.id),
              startActionPane: ActionPane(
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    autoClose: false,
                    onPressed: (ctx) async {
                      bool confirmed = await _showDeleteConfirmation(context, title);
                      if (confirmed) { doc.reference.delete(); }
                      Slidable.of(ctx)?.close();
                    },
                    backgroundColor: Colors.red,
                    icon: Icons.delete,
                    label: l10n.deleteButtonDelete,
                  ),
                ],
              ),
              endActionPane: ActionPane(
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    autoClose: false,
                    onPressed: (ctx) {
                      _navigateToEditGrade(doc);
                      Slidable.of(ctx)?.close();
                    },
                    backgroundColor: Colors.blue,
                    icon: Icons.edit,
                    label: l10n.editButton,
                  ),
                ],
              ),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 4.0),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${data['grade']}/${data['totalGrade']}'),
                  ),
                  title: Text(title),
                  subtitle: Text(DateFormat.yMMMEd(l10n.localeName).format(date)),
                  trailing: Text(
                    data['esteem'] ?? '...',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // (قايمة الدفعات - مع السحب)
  Widget _buildPaymentsList(String studentId, AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('payments')
          .where('studentId', isEqualTo: studentId)
          .orderBy('paymentDate', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text(l10n.paymentsNoPayments));
        }
        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final date = (data['paymentDate'] as Timestamp).toDate();
            final amount = data['amount'] ?? 0.0;
            final title = l10n.paymentAmount(amount.toString());

            return Slidable(
              key: Key(doc.id),
              startActionPane: ActionPane(
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    autoClose: false,
                    onPressed: (ctx) async {
                      bool confirmed = await _showDeleteConfirmation(context, title);
                      if (confirmed) { doc.reference.delete(); }
                      Slidable.of(ctx)?.close();
                    },
                    backgroundColor: Colors.red,
                    icon: Icons.delete,
                    label: l10n.deleteButtonDelete,
                  ),
                ],
              ),
              endActionPane: ActionPane(
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    autoClose: false,
                    onPressed: (ctx) {
                      _navigateToEditPayment(doc);
                      Slidable.of(ctx)?.close();
                    },
                    backgroundColor: Colors.blue,
                    icon: Icons.edit,
                    label: l10n.editButton,
                  ),
                ],
              ),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 4.0),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green[100],
                    child: Icon(Icons.monetization_on_outlined, color: Colors.green[700]),
                  ),
                  title: Text(title),
                  subtitle: Text(DateFormat.yMMMEd(l10n.localeName).format(date)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // (سجل الغياب - للقراءة فقط)
  Widget _buildAttendanceList(String studentId, String? groupId, AppLocalizations l10n) {
    if (groupId == null) {
      return Center(child: Text(l10n.errorNoGroupData));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('attendance')
          .where('groupId', isEqualTo: groupId)
          .where('userId', isEqualTo: currentUserId)
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text(l10n.attendanceNoRecords));
        }

        final List<Map<String, dynamic>> studentAttendanceLog = [];

        for (var doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final statusMap = data['status'] as Map<String, dynamic>;

          if (statusMap.containsKey(studentId)) {
            final status = statusMap[studentId];
            final date = (data['date'] as Timestamp).toDate();

            if (status != 'present') {
              studentAttendanceLog.add({
                'date': date,
                'status': status,
              });
            }
          }
        }

        if (studentAttendanceLog.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 60),
                  const SizedBox(height: 16),
                  Text(l10n.attendanceAllPresent, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: studentAttendanceLog.length,
          itemBuilder: (context, index) {
            final log = studentAttendanceLog[index];
            final String status = log['status'];

            IconData icon;
            Color color;
            String statusText;

            switch (status) {
              case 'absent':
                icon = Icons.cancel_outlined;
                color = Colors.red;
                statusText = l10n.attendanceStatusAbsent;
                break;
              case 'late':
                icon = Icons.schedule_outlined;
                color = Colors.orange;
                statusText = l10n.attendanceStatusLate;
                break;
              case 'excused':
                icon = Icons.note_alt_outlined;
                color = Colors.blue;
                statusText = l10n.attendanceStatusExcused;
                break;
              default:
                icon = Icons.help_outline;
                color = Colors.grey;
                statusText = l10n.attendanceStatusOther;
            }

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4.0),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(icon, color: color),
                ),
                title: Text(statusText, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                subtitle: Text(DateFormat.yMMMEd(l10n.localeName).format(log['date'])),
              ),
            );
          },
        );
      },
    );
  }
}