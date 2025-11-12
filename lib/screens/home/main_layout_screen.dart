import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io'; // (عشان "File")

// --- (الـتـصـلـيـح هـنـا) ---
import 'package:open_filex/open_filex.dart'; // (استخدمنا الباكيدج الجديدة)
// --- (نهاية التصليح) ---

// (باقي الـ imports العادية)
import 'package:almunazzem/screens/financials/financial_screen.dart';
import 'package:almunazzem/screens/groups/groups_screen.dart';
import 'package:almunazzem/screens/home/home_screen.dart';
import 'package:almunazzem/screens/students/all_students_screen.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;

  // (المفاتيح)
  final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _groupsNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _allStudentsNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _financialsNavigatorKey = GlobalKey<NavigatorState>();
  late final List<GlobalKey<NavigatorState>> _navigatorKeys;
  late final List<Widget> _screens;

  // (متغيرات التحميل)
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String _downloadStatus = '';

  @override
  void initState() {
    super.initState();

    _navigatorKeys = [
      _homeNavigatorKey,
      _groupsNavigatorKey,
      _allStudentsNavigatorKey,
      _financialsNavigatorKey,
    ];

    _screens = [
      TabNavigator(navigatorKey: _homeNavigatorKey, rootPage: HomeScreen()),
      TabNavigator(navigatorKey: _groupsNavigatorKey, rootPage: GroupsScreen()),
      TabNavigator(navigatorKey: _allStudentsNavigatorKey, rootPage: AllStudentsScreen()),
      TabNavigator(navigatorKey: _financialsNavigatorKey, rootPage: FinancialScreen()),
    ];

    Future.delayed(const Duration(seconds: 1), () {
      _checkForUpdates();
    });
  }

  // --- (دالة "التشيك" عن التحديثات - زي ما هي) ---
  Future<void> _checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuildNumber = int.parse(packageInfo.buildNumber);

      final doc = await FirebaseFirestore.instance
          .collection('app_config')
          .doc('version')
          .get();

      if (!doc.exists) return;

      final data = doc.data()!;
      final latestBuildNumber = data['latest_version_code'] as int;
      final downloadUrl = data['download_url'] as String;

      if (latestBuildNumber > currentBuildNumber) {
        _showUpdateDialog(downloadUrl);
      }

    } catch (e) {
      print('Error checking for updates: $e');
    }
  }

  // --- (دالة "عرض الدايالوج" - زي ما هي) ---
  void _showUpdateDialog(String downloadUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('تحديث جديد متوفر!'), // (لسه هنترجمها)

                content: _isDownloading
                    ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(value: _downloadProgress > 0 ? _downloadProgress / 100 : null),
                    const SizedBox(height: 16),
                    Text(_downloadStatus),
                  ],
                )
                    : const Text('يوجد إصدار أحدث من التطبيق. هل تريد تحميله الآن؟'),

                actions: _isDownloading
                    ? []
                    : [
                  TextButton(
                    child: const Text('لاحقاً'),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                  ElevatedButton(
                    child: const Text('تحديث الآن'),
                    onPressed: () {
                      _downloadAndInstallUpdate(ctx, setDialogState, downloadUrl);
                    },
                  ),
                ],
              );
            }
        );
      },
    );
  }

  // --- (دالة "التحميل والتثبيت" - تعديل) ---
  Future<void> _downloadAndInstallUpdate(BuildContext dialogContext, StateSetter setDialogState, String url) async {

    setDialogState(() {
      _isDownloading = true;
      _downloadStatus = 'جارٍ التحميل... 0%';
    });

    try {
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/app-release.apk';

      final dio = Dio();
      await dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).floor();
            setDialogState(() {
              _downloadProgress = progress.toDouble();
              _downloadStatus = 'جارٍ التحميل... $progress%';
            });
          }
        },
      );

      setDialogState(() {
        _downloadStatus = 'اكتمل التحميل. جارٍ فتح المثبت...';
      });

      Navigator.of(dialogContext).pop();

      // --- (الـتـصـلـيـح هـنـا) ---
      // (استخدمنا "OpenFilex" بدل "OpenFile")
      final result = await OpenFilex.open(filePath);
      // --- (نهاية التصليح) ---

      if (result.type != ResultType.done) {
        throw Exception('Could not open file: ${result.message}');
      }

    } catch (e) {
      if (mounted) Navigator.of(dialogContext).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل تحميل التحديث: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() {
        _isDownloading = false;
        _downloadProgress = 0.0;
      });
    }
  }

  // (دالة خطف زرار الرجوع - زي ما هي)
  void _onPopInvoked(bool didPop) {
    if (didPop) return;
    final navigatorKey = _navigatorKeys[_selectedIndex];
    if (navigatorKey.currentState != null && navigatorKey.currentState!.canPop()) {
      navigatorKey.currentState!.pop();
    } else {
      SystemNavigator.pop();
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      onPopInvoked: _onPopInvoked,
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home), label: l10n.tabHome),
            BottomNavigationBarItem(icon: Icon(Icons.group), label: l10n.tabGroups),
            BottomNavigationBarItem(icon: Icon(Icons.people_alt_outlined), label: l10n.tabAllStudents),
            BottomNavigationBarItem(icon: Icon(Icons.attach_money), label: l10n.tabFinancials),
          ],
          currentIndex: _selectedIndex,
          onTap: (int index) {
            if (_selectedIndex == index) {
              _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
            } else {
              setState(() {
                _selectedIndex = index;
              });
            }
          },
        ),
      ),
    );
  }
}

// (الـ TabNavigator زي ما هو)
class TabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget rootPage;

  const TabNavigator({
    super.key,
    required this.navigatorKey,
    required this.rootPage,
  });

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (routeSettings) {
        return MaterialPageRoute(
          builder: (context) => rootPage,
        );
      },
    );
  }
}