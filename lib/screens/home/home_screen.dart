import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
// (جديد) استيراد ملفات الترجمة
import 'package:almunazzem/l10n/generated/app_localizations.dart';
// (جديد) استيراد مايسترو اللغة (عشان التاريخ)
import 'package:almunazzem/providers/locale_provider.dart';

import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/widgets/my_drawer.dart';
import 'package:almunazzem/screens/schedule/schedule_screen.dart';
import 'package:almunazzem/screens/attendance/attendance_screen.dart';
import 'package:almunazzem/screens/grades/grade_form_screen.dart';
import 'package:almunazzem/screens/financials/payment_form_screen.dart';


// --- 1. الشاشة الرئيسية (بقت StatefulWidget عشان الـ KeepAlive) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {

  // (عشان نحافظ على الحالة)
  @override
  bool get wantKeepAlive => true;

  // (دالة فتح الشاشات)
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => screen));
  }

  // (Widget مساعد لعنوان كل قسم)
  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 24.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // (تفعيل الـ KeepAlive)
    final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {

        // (جبنا الترجمة "جوه" الـ Consumer عشان نضمن إنها "فريش")
        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
          drawer: const MyDrawer(),
          appBar: AppBar(
            title: Text(l10n.tabHome), // (ترجمة)
          ),

          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _UpcomingClassCard(currentUserId: currentUserId, l10n: l10n),
              _buildSectionTitle(l10n.homeOverview, themeProvider.primaryColor), // (ترجمة)
              _buildStatsCards(context, currentUserId, l10n),
              _buildSectionTitle(l10n.homeQuickActions, themeProvider.primaryColor), // (ترجمة)
              _buildQuickActionsGrid(context, l10n),
            ],
          ),
        );
      },
    );
  }

  // (Widget كروت الإحصائيات)
  Widget _buildStatsCards(BuildContext context, String currentUserId, AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('groups')
          .where('userId', isEqualTo: currentUserId)
          .snapshots(),
      builder: (context, snapshot) {

        int groupCount = 0;
        int totalStudents = 0;

        if (snapshot.hasData) {
          final groups = snapshot.data!.docs;
          groupCount = groups.length;

          for (var group in groups) {
            final data = group.data() as Map<String, dynamic>;
            totalStudents += (data['studentCount'] ?? 0) as int;
          }
        }

        return Row(
          children: [
            Expanded(
              child: _StatCard(
                title: l10n.homeGroupsTotal, // (ترجمة)
                count: groupCount.toString(),
                icon: Icons.group_work,
                color: Colors.blue,
                isLoading: !snapshot.hasData,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatCard(
                title: l10n.homeStudentsTotal, // (ترجمة)
                count: totalStudents.toString(),
                icon: Icons.person,
                color: Colors.orange,
                isLoading: !snapshot.hasData,
              ),
            ),
          ],
        );
      },
    );
  }

  // (Widget أزرار الإجراءات السريعة)
  Widget _buildQuickActionsGrid(BuildContext context, AppLocalizations l10n) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _ActionCard(
          title: l10n.homeActionAttendance, // (ترجمة)
          icon: Icons.check_circle_outline,
          onTap: () { _navigateTo(context, const AttendanceScreen()); },
        ),
        _ActionCard(
          title: l10n.homeActionGrades, // (ترجمة)
          icon: Icons.star_border,
          onTap: () {
            _navigateTo(context, const GradeFormScreen());
          },
        ),
        _ActionCard(
          title: l10n.homeActionSchedule, // (ترجمة)
          icon: Icons.calendar_today_outlined,
          onTap: () {
            _navigateTo(context, const ScheduleScreen());
          },
        ),
        _ActionCard(
          title: l10n.homeActionPayment, // (ترجمة)
          icon: Icons.add_card,
          onTap: () {
            _navigateTo(context, const PaymentFormScreen());
          },
        ),
      ],
    );
  }
}


// --- (Widgets مساعدة خاصة بالصفحة دي) ---

// (كارت الحصة القادمة - المتصلح 100%)
class _UpcomingClassCard extends StatefulWidget {
  final String currentUserId;
  final AppLocalizations l10n;
  const _UpcomingClassCard({required this.currentUserId, required this.l10n});

  @override
  State<_UpcomingClassCard> createState() => _UpcomingClassCardState();
}

class _UpcomingClassCardState extends State<_UpcomingClassCard> {
  Timer? _timer;
  Duration _timeRemaining = Duration.zero;
  DocumentSnapshot? _upcomingClass;
  StreamSubscription? _streamSubscription;

  @override
  void initState() {
    super.initState();
    _listenToUpcomingClass();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_upcomingClass != null) {
        final difference = _calculateDifference(_upcomingClass);
        if (difference.inSeconds != _timeRemaining.inSeconds) {
          if (mounted) setState(() => _timeRemaining = difference);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _streamSubscription?.cancel();
    super.dispose();
  }

  void _listenToUpcomingClass() {
    final query = FirebaseFirestore.instance
        .collection('schedules')
        .where('userId', isEqualTo: widget.currentUserId)
        .where(
        'startTime',
        isGreaterThan: Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 1)))
    )
        .orderBy('startTime')
        .limit(1);

    _streamSubscription = query.snapshots().listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        _upcomingClass = snapshot.docs.first;
        _updateCountdown();
      } else {
        _upcomingClass = null;
        if (mounted) setState(() => _timeRemaining = Duration.zero);
      }
    });
  }

  void _updateCountdown() {
    final difference = _calculateDifference(_upcomingClass);
    if (mounted) setState(() => _timeRemaining = difference);
  }

  Duration _calculateDifference(DocumentSnapshot? classDoc) {
    if (classDoc == null) return Duration.zero;
    final startTime = ((classDoc.data() as Map<String, dynamic>)['startTime'] as Timestamp).toDate();
    return startTime.difference(DateTime.now());
  }

  String _formatDuration(Duration duration) {
    if (duration == Duration.zero) return '--:--:--';
    if (duration.isNegative) {
      if (duration.inHours < -1 && mounted) {
        setState(() { _upcomingClass = null; });
      }
      return widget.l10n.homeClassNow; // (ترجمة)
    }
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    // (هنجيب اللغة "جوه" الـ build)
    final locale = AppLocalizations.of(context)!.localeName;

    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.l10n.homeUpcomingClass, // (ترجمة)
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),

            if (_upcomingClass == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                      widget.l10n.homeNoUpcomingClass, // (ترجمة)
                      style: const TextStyle(fontSize: 16)
                  ),
                ),
              ),

            if (_upcomingClass != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.alarm, color: Colors.blue, size: 40),
                title: Text(
                  (_upcomingClass!.data() as Map<String, dynamic>)['title'] ?? '...',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  // (تعديل: بقى بيستخدم اللغة الحالية)
                  DateFormat.yMMMEd(locale).add_jm().format(
                      ((_upcomingClass!.data() as Map<String, dynamic>)['startTime'] as Timestamp).toDate()
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
                trailing: Text(
                  _formatDuration(_timeRemaining),
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _timeRemaining.isNegative ? Colors.red : Colors.green
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


// (كارت الإحصائيات الذكي - StatefulWidget)
class _StatCard extends StatefulWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;
  final bool isLoading;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.isLoading,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}
class _StatCardState extends State<_StatCard> {
  bool _isObscured = true;
  Timer? _autoHideTimer;
  @override
  void dispose() {
    _autoHideTimer?.cancel();
    super.dispose();
  }
  void _toggleVisibility() {
    _autoHideTimer?.cancel();
    setState(() => _isObscured = !_isObscured);
    if (!_isObscured) {
      final duration = Provider.of<ThemeProvider>(context, listen: false).obscureDelay;
      _autoHideTimer = Timer(Duration(seconds: duration), () {
        if (mounted) setState(() => _isObscured = true);
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(widget.icon, size: 40, color: widget.color),
                IconButton(
                  icon: Icon(_isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: _toggleVisibility,
                  color: Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.isLoading)
              const CircularProgressIndicator(strokeWidth: 2)
            else
              Text(
                _isObscured ? '****' : widget.count,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 4),
            Text(widget.title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// (كارت الإجراء السريع - StatelessWidget)
class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _ActionCard({ required this.title, required this.icon, required this.onTap });
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).primaryColor),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}