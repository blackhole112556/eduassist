import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/providers/locale_provider.dart'; // (جديد)
import 'package:almunazzem/l10n/generated/app_localizations.dart'; // (جديد)
import 'package:almunazzem/screens/schedule/add_schedule_item_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  // (قايمة أيام الأسبوع بالعربي)
  final List<String> _weekDaysAr = [
    'السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'
  ];
  // (قايمة أيام الأسبوع بالإنجليزي)
  final List<String> _weekDaysEn = [
    'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'
  ];

  // (الـ Map بتاع فايربيز ثابت)
  final List<int> _weekDayMap = [6, 7, 1, 2, 3, 4, 5];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _setInitialTab();
  }

  void _setInitialTab() {
    int todayWeekday = DateTime.now().weekday;
    int todayIndex = _weekDayMap.indexOf(todayWeekday);
    if (todayIndex != -1) {
      _tabController.index = todayIndex;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // (لو اللغة اتغيرت، ظبط الـ Tab)
    _setInitialTab();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToEditScreen(DocumentSnapshot scheduleDoc) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => AddScheduleItemScreen(scheduleDoc: scheduleDoc),
    ));
  }

  String _formatDuration(Duration duration, AppLocalizations l10n) {
    if (duration.isNegative || duration.inMinutes == 0) return '';
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    String result = '';
    if (hours > 0) result += '$hours س ';
    if (minutes > 0) result += '$minutes د';
    return result.trim();
  }

  // --- Widget مساعد لعرض قايمة الحصص ---
  Widget _buildScheduleList(Stream<QuerySnapshot> stream, AppLocalizations l10n) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text(l10n.scheduleNoClasses)); // (ترجمة)
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final startTime = (data['startTime'] as Timestamp).toDate();
            final endTime = (data['endTime'] as Timestamp).toDate();

            final duration = endTime.difference(startTime);
            final durationString = _formatDuration(duration, l10n);

            final timeFormat = DateFormat.jm(l10n.localeName); // (ترجمة)
            final timeRange = '${timeFormat.format(startTime)} - ${timeFormat.format(endTime)}';

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(timeFormat.format(startTime).split(' ')[0]),
                ),
                title: Text(data['title']),
                subtitle: Text('$timeRange  ($durationString)'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                      onPressed: () {
                        _navigateToEditScreen(doc);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(l10n.deleteConfirmTitle),
                              content: Text(l10n.deleteConfirmContent(data['title'])),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancelButton)),
                                TextButton(
                                    onPressed: () {
                                      doc.reference.delete();
                                      Navigator.of(ctx).pop();
                                    },
                                    child: Text(l10n.deleteButtonDelete, style: TextStyle(color: Colors.red))
                                ),
                              ],
                            )
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // (هنجيب اللغة والترجمة)
    final l10n = AppLocalizations.of(context)!;
    final locale = Provider.of<LocaleProvider>(context).locale;

    // (هنجيب قايمة الأيام الصح)
    final weekDays = (locale.languageCode == 'ar') ? _weekDaysAr : _weekDaysEn;

    // (بنستخدم Consumer عشان الـ TabBar يغير لونه)
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {

        // (الـ Stream بتاع "حصص اليوم")
        final now = DateTime.now();
        final startOfToday = DateTime(now.year, now.month, now.day);
        final endOfToday = startOfToday.add(const Duration(days: 1));

        final todayStream = FirebaseFirestore.instance
            .collection('schedules')
            .where('userId', isEqualTo: currentUserId)
            .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
            .where('startTime', isLessThan: Timestamp.fromDate(endOfToday))
            .orderBy('startTime')
            .snapshots();

        // (الـ Stream بتاع "حصص الأسبوع")
        Stream<QuerySnapshot> buildWeeklyStream(int weekday) {
          return FirebaseFirestore.instance
              .collection('schedules')
              .where('userId', isEqualTo: currentUserId)
              .where('dayOfWeek', isEqualTo: weekday)
              .orderBy('startTime')
              .snapshots();
        }

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.scheduleTitle), // (ترجمة)
              bottom: TabBar(
                tabs: [
                  Tab(text: l10n.scheduleTabToday), // (ترجمة)
                  Tab(text: l10n.scheduleTabWeek), // (ترجمة)
                ],
              ),
            ),
            body: TabBarView(
              children: [
                // --- 1. شاشة "حصص اليوم" ---
                _buildScheduleList(todayStream, l10n),

                // --- 2. شاشة "جدول الأسبوع" ---
                Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabs: weekDays.map((day) => Tab(text: day)).toList(), // (ترجمة)
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: _weekDayMap.map((dayNumber) {
                          return _buildScheduleList(buildWeeklyStream(dayNumber), l10n);
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              child: const Icon(Icons.add),
              tooltip: l10n.scheduleFormTitleAdd, // (ترجمة)
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (ctx) => const AddScheduleItemScreen(),
                ));
              },
            ),
          ),
        );
      },
    );
  }
}