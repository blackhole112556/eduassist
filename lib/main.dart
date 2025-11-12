// (ده ملف main.dart الكامل)
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/generated/app_localizations.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/verify_email_screen.dart';
import 'screens/home/main_layout_screen.dart';
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('ar', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    final localeProvider = Provider.of<LocaleProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    return MaterialApp(
      // --- (الـتـعـديـل هـنـا) ---
      // (ده هيخلي "اسم التطبيق" نفسه يتقلب إنجليزي لو اللغة اتغيرت)
      onGenerateTitle: (context) {
        return AppLocalizations.of(context)!.appName;
      },
      // --- (نهاية التعديل) ---

      debugShowCheckedModeBanner: false,

      locale: localeProvider.locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        primarySwatch: themeProvider.primaryColor,
        brightness: Brightness.light,
        fontFamily: 'Cairo',
      ),
      darkTheme: ThemeData(
        primarySwatch: themeProvider.primaryColor,
        brightness: Brightness.dark,
        fontFamily: 'Cairo',
      ),
      themeMode: themeProvider.themeMode,

      builder: (context, child) {
        return Consumer<ThemeProvider>(
          builder: (context, provider, _) {
            return Theme(
              data: ThemeData(
                primarySwatch: provider.primaryColor,
                brightness: provider.themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
                fontFamily: 'Cairo',
              ),
              child: child!,
            );
          },
        );
      },

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            if (snapshot.data!.emailVerified) {
              return const MainLayoutScreen();
            } else {
              return const VerifyEmailScreen();
            }
          }
          return const LoginScreen();
        },
      ),
    );
  }
}