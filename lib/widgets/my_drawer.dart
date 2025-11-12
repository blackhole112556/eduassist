import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart'; // (عشان تسجيل الخروج)
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart'; // (عشان رقم الإصدار)
import 'package:almunazzem/l10n/generated/app_localizations.dart';

// (استيراد الشاشات)
import 'package:almunazzem/screens/settings/settings_screen.dart';
import 'package:almunazzem/screens/profile/teacher_profile_screen.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  final String _userId = FirebaseAuth.instance.currentUser!.uid;

  // (دالة "فتح الروابط" - اتعدلت عشان التليفون)
  Future<void> _launchURL(String url, AppLocalizations l10n) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorCannotCall)), // (بقت مترجمة)
        );
      }
    }
  }

  // (جديد) دالة "عن التطبيق"
  void _showAboutDialog(BuildContext context, AppLocalizations l10n) async {
    // (هنجيب رقم الإصدار)
    final packageInfo = await PackageInfo.fromPlatform();
    final version = '${packageInfo.version}+${packageInfo.buildNumber}';

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aboutTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // (1. الأيقونة)
            Center(
              child: Image.asset(
                'assets/images/app_logo.png',
                height: 60,
                width: 60,
              ),
            ),
            const SizedBox(height: 16),
            // (2. اسم التطبيق)
            Center(
              child: Text(
                l10n.appName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            // (3. المحتوى)
            Text(l10n.aboutAppContent),
            const Divider(height: 24),
            // (4. الإصدار)
            Text('${l10n.aboutAppVersion}: $version'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.closeButton),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Drawer(
      child: Column(
        children: [
          // (الهيدر اللايف)
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(_userId).snapshots(),
            builder: (context, snapshot) {

              String userName = '...';
              String userEmail = FirebaseAuth.instance.currentUser?.email ?? '...';
              String initial = '?';

              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                userName = data['name'] ?? '...';
                if (userName.isNotEmpty) {
                  initial = userName[0].toUpperCase();
                }
              }

              return UserAccountsDrawerHeader(
                accountName: Text(userName),
                accountEmail: Text(userEmail),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.background,
                  child: Text(
                    initial,
                    style: TextStyle(fontSize: 40.0, color: Theme.of(context).primaryColor),
                  ),
                ),
                otherAccountsPictures: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    tooltip: l10n.teacherProfileEditTooltip,
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (ctx) => const TeacherProfileScreen()),
                      );
                    },
                  )
                ],
              );
            },
          ),

          // (الأزرار المترجمة)
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(l10n.drawerMyProfile),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const TeacherProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(l10n.drawerSettings),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const SettingsScreen()),
              );
            },
          ),

          // --- (جديد) زرار "عن التطبيق" ---
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutTitle),
            onTap: () {
              Navigator.of(context).pop();
              _showAboutDialog(context, l10n);
            },
          ),

          // --- (تعديل) زرار "تواصل معنا" ---
          ListTile(
            leading: const Icon(Icons.call_outlined), // (غيرنا الأيقونة)
            title: Text(l10n.drawerContactUs),
            onTap: () {
              // (غيرنا اللينك)
              _launchURL('tel:${l10n.contactPhone}', l10n);
            },
          ),

          ListTile(
            leading: const Icon(Icons.star_rate),
            title: Text(l10n.drawerRateApp),
            onTap: () {
              _launchURL('https://play.google.com/store/apps/details?id=com.mohamedhossam.almunazzem', l10n);
            },
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(l10n.drawerLogout, style: const TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.of(context).pop();
              await GoogleSignIn().signOut(); // (اخرج من جوجل)
              await FirebaseAuth.instance.signOut(); // (اخرج من فايربيز)
            },
          ),
        ],
      ),
    );
  }
}