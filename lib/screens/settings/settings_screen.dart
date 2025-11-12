import 'dart:io'; // (عشان التحميل)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restart_app/restart_app.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // (عشان التحديث)
import 'package:package_info_plus/package_info_plus.dart'; // (عشان التحديث)
import 'package:dio/dio.dart'; // (عشان التحديث)
import 'package:open_filex/open_filex.dart'; // (عشان التحديث)
import 'package:path_provider/path_provider.dart'; // (عشان التحديث)

// (استيراد ملفاتنا)
import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/providers/locale_provider.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';
import 'package:almunazzem/screens/account/change_email_screen.dart';
import 'package:almunazzem/screens/account/change_password_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  // --- (جديد) متغيرات التحديث ---
  String _appVersion = ''; // (عشان نعرض رقم الإصدار)
  bool _isCheckingForUpdate = false; // (عشان نعرض "..." جنب الزرار)
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String _downloadStatus = '';

  @override
  void initState() {
    super.initState();
    _getAppVersion();
  }

  // (جديد) دالة جلب رقم الإصدار
  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
      });
    }
  }

  // --- (جديد) كل لوجيك التحديث اتنقل هنا ---

  Future<void> _checkForUpdates() async {
    final l10n = AppLocalizations.of(context)!;
    if (!mounted) return;

    setState(() => _isCheckingForUpdate = true);

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuildNumber = int.parse(packageInfo.buildNumber);

      final doc = await FirebaseFirestore.instance
          .collection('app_config')
          .doc('version')
          .get();

      if (!doc.exists) {
        throw Exception('Config not found');
      }

      final data = doc.data()!;
      final latestBuildNumber = data['latest_version_code'] as int;
      final downloadUrl = data['download_url'] as String;

      if (!mounted) return;

      if (latestBuildNumber > currentBuildNumber) {
        _showUpdateDialog(context, l10n, downloadUrl);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.aboutNoUpdate), backgroundColor: Colors.green),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorGeneric}: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingForUpdate = false);
      }
    }
  }

  void _showUpdateDialog(BuildContext context, AppLocalizations l10n, String downloadUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: Text(l10n.updateTitle),

                content: _isDownloading
                    ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(value: _downloadProgress > 0 ? _downloadProgress / 100 : null),
                    const SizedBox(height: 16),
                    Text(_downloadStatus),
                  ],
                )
                    : Text(l10n.updateContent),

                actions: _isDownloading
                    ? []
                    : [
                  TextButton(
                    child: Text(l10n.themeConfirmLater),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                  ElevatedButton(
                    child: Text(l10n.updateButton),
                    onPressed: () {
                      _downloadAndInstallUpdate(ctx, setDialogState, downloadUrl, l10n);
                    },
                  ),
                ],
              );
            }
        );
      },
    );
  }

  Future<void> _downloadAndInstallUpdate(BuildContext dialogContext, StateSetter setDialogState, String url, AppLocalizations l10n) async {

    setDialogState(() {
      _isDownloading = true;
      _downloadStatus = l10n.downloadStatusDownloading('0');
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
              _downloadStatus = l10n.downloadStatusDownloading(progress.toString());
            });
          }
        },
      );

      setDialogState(() {
        _downloadStatus = l10n.downloadStatusComplete;
      });

      // (انتظر ثانية قبل قفل الدايالوج)
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.of(dialogContext).pop();

      final result = await OpenFilex.open(filePath);

      if (result.type != ResultType.done) {
        throw Exception('Could not open file: ${result.message}');
      }

    } catch (e) {
      if (mounted) Navigator.of(dialogContext).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.downloadError}: ${e.toString()}')),
      );
    } finally {
      // (تأكد من رجوع الحالة لو المستخدم قفل)
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _downloadProgress = 0.0;
        });
      }
    }
  }

  // --- (دوال الإعدادات) ---

  void _showRestartDialog(BuildContext context, VoidCallback onApply, VoidCallback onLater) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.themeConfirmTitle),
          content: Text(l10n.themeConfirmContent),
          actions: [
            TextButton(
              child: Text(l10n.cancelButton),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            TextButton(
              child: Text(l10n.themeConfirmLater),
              onPressed: () {
                onLater(); // (الدالة "الباردة")
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.themeSaved)),
                );
              },
            ),
            ElevatedButton(
              child: Text(l10n.themeConfirmNow),
              onPressed: () {
                onApply(); // (الدالة "الساخنة")
                Navigator.of(ctx).pop();
                Restart.restartApp();
              },
            ),
          ],
        );
      },
    );
  }

  void _showColorPickerDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.colorChoose),
          content: Wrap(
            spacing: 12.0,
            runSpacing: 12.0,
            alignment: WrapAlignment.center,
            children: [
              _buildColorChoice(ctx, Colors.purple, themeProvider),
              _buildColorChoice(ctx, Colors.blue, themeProvider),
              _buildColorChoice(ctx, Colors.green, themeProvider),
              _buildColorChoice(ctx, Colors.orange, themeProvider),
              _buildColorChoice(ctx, Colors.red, themeProvider),
              _buildColorChoice(ctx, Colors.teal, themeProvider),
              _buildColorChoice(ctx, Colors.indigo, themeProvider),
              _buildColorChoice(ctx, Colors.brown, themeProvider),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.closeButton),
            ),
          ],
        );
      },
    );
  }

  Widget _buildColorChoice(BuildContext context, MaterialColor color, ThemeProvider provider) {
    final bool isSelected = provider.primaryColor == color;
    final navigator = Navigator.of(context);
    return GestureDetector(
      onTap: () {
        provider.setPrimaryColor(color);
        navigator.pop();
      },
      child: CircleAvatar(
        radius: 22,
        backgroundColor: color[500],
        child: isSelected
            ? const Icon(Icons.check, color: Colors.white, size: 24)
            : null,
      ),
    );
  }


  void _showDelayDialog(BuildContext context, ThemeProvider provider, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.privacyDurationTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<int>(
                title: Text(l10n.duration3Seconds),
                value: 3,
                groupValue: provider.obscureDelay,
                onChanged: (value) {
                  final navigator = Navigator.of(ctx);
                  provider.setObscureDelay(value!);
                  navigator.pop();
                },
              ),
              RadioListTile<int>(
                title: Text(l10n.duration5Seconds),
                value: 5,
                groupValue: provider.obscureDelay,
                onChanged: (value) {
                  final navigator = Navigator.of(ctx);
                  provider.setObscureDelay(value!);
                  navigator.pop();
                },
              ),
              RadioListTile<int>(
                title: Text(l10n.duration10Seconds),
                value: 10,
                groupValue: provider.obscureDelay,
                onChanged: (value) {
                  final navigator = Navigator.of(ctx);
                  provider.setObscureDelay(value!);
                  navigator.pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final themeProviderNoListen = Provider.of<ThemeProvider>(context, listen: false);

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.settingsTitle),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // --- Card 1: اللغة ---
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text(
                          l10n.language,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.primaryColor,
                          ),
                        ),
                      ),
                      RadioListTile<Locale>(
                        title: const Text('العربية'),
                        secondary: const Text('🇪🇬'),
                        value: const Locale('ar'),
                        groupValue: localeProvider.locale,
                        onChanged: (locale) {
                          if (locale != null) {
                            localeProvider.setLocale(locale);
                          }
                        },
                      ),
                      RadioListTile<Locale>(
                        title: const Text('English'),
                        secondary: const Text('🇺🇸'),
                        value: const Locale('en'),
                        groupValue: localeProvider.locale,
                        onChanged: (locale) {
                          if (locale != null) {
                            localeProvider.setLocale(locale);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // --- Card 2: المظهر (بيطلب ريستارت) ---
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text(
                          l10n.theme,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.primaryColor,
                          ),
                        ),
                      ),
                      RadioListTile<ThemeMode>(
                        title: Text(l10n.themeLight),
                        secondary: const Icon(Icons.wb_sunny_outlined),
                        value: ThemeMode.light,
                        groupValue: themeProvider.themeMode,
                        onChanged: (mode) {
                          if (mode == null || mode == themeProvider.themeMode) return;
                          _showRestartDialog(
                              context,
                                  () => themeProvider.setThemeMode(mode),
                                  () => themeProviderNoListen.saveThemeMode(mode)
                          );
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: Text(l10n.themeDark),
                        secondary: const Icon(Icons.nightlight_round),
                        value: ThemeMode.dark,
                        groupValue: themeProvider.themeMode,
                        onChanged: (mode) {
                          if (mode == null || mode == themeProvider.themeMode) return;
                          _showRestartDialog(
                              context,
                                  () => themeProvider.setThemeMode(mode),
                                  () => themeProviderNoListen.saveThemeMode(mode)
                          );
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: Text(l10n.themeSystem),
                        secondary: const Icon(Icons.brightness_auto_outlined),
                        value: ThemeMode.system,
                        groupValue: themeProvider.themeMode,
                        onChanged: (mode) {
                          if (mode == null || mode == themeProvider.themeMode) return;
                          _showRestartDialog(
                              context,
                                  () => themeProvider.setThemeMode(mode),
                                  () => themeProviderNoListen.saveThemeMode(mode)
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // --- Card 3: اللون (تغيير "بارد") ---
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text(
                          l10n.colorTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.primaryColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.color_lens_outlined),
                        ),
                        title: Text(l10n.colorChoose),
                        trailing: CircleAvatar(
                          backgroundColor: themeProvider.primaryColor,
                          radius: 14,
                        ),
                        onTap: () {
                          _showColorPickerDialog(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // --- Card 4: الأمان ---
              const SizedBox(height: 24),
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text(
                          l10n.securityTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.primaryColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.email_outlined),
                        ),
                        title: Text(l10n.securityChangeEmail),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (ctx) => const ChangeEmailScreen(),
                          ));
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.lock_outline),
                        ),
                        title: Text(l10n.securityChangePassword),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (ctx) => const ChangePasswordScreen(),
                          ));
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // --- Card 5: الخصوصية ---
              const SizedBox(height: 24),
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text(
                          l10n.privacyTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.primaryColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.timer_outlined),
                        ),
                        title: Text(l10n.privacyDurationTitle),
                        subtitle: Text(l10n.privacyDurationSubtitle(themeProvider.obscureDelay.toString())),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          _showDelayDialog(context, themeProvider, l10n);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // --- (جديد) Card 6: عن التطبيق ---
              const SizedBox(height: 24),
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text(
                          l10n.aboutTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.primaryColor,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.info_outline),
                        ),
                        title: Text(l10n.aboutAppVersion),
                        subtitle: Text(_appVersion.isEmpty ? '...' : _appVersion),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.system_update_alt_outlined),
                        ),
                        title: Text(l10n.aboutCheckForUpdates),
                        trailing: _isCheckingForUpdate
                            ? const CircularProgressIndicator()
                            : const Icon(Icons.arrow_forward_ios),
                        onTap: _isCheckingForUpdate ? null : () => _checkForUpdates(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}