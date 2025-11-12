import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart'; // (جديد)

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isEmailVerified = false;
  bool _canResendEmail = true;
  Timer? _timer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isEmailVerified = FirebaseAuth.instance.currentUser!.emailVerified;

    if (!_isEmailVerified) {
      sendVerificationEmail(isInitial: true);
      _timer = Timer.periodic(
        const Duration(seconds: 5),
            (_) => checkEmailVerified(),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> checkEmailVerified() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await FirebaseAuth.instance.currentUser!.reload();

      if (!mounted) return;
      setState(() {
        _isEmailVerified = FirebaseAuth.instance.currentUser!.emailVerified;
      });

      if (_isEmailVerified) {
        _timer?.cancel();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorNetwork)),
      );
    }
  }

  Future<void> sendVerificationEmail({bool isInitial = false}) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final user = FirebaseAuth.instance.currentUser!;
      if (!isInitial) {
        setState(() => _canResendEmail = false);
      }
      await user.sendEmailVerification();

      if (!mounted) return;
      if (!isInitial) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.verifyEmailResentSuccess)),
        );
      }

      await Future.delayed(const Duration(seconds: 30));
      if (!mounted) return;
      setState(() => _canResendEmail = true);
    } catch (e) {
      if (mounted) {
        setState(() => _canResendEmail = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> checkVerificationStatus() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.currentUser!.reload();
      final isVerified = FirebaseAuth.instance.currentUser!.emailVerified;
      if (!mounted) return;

      if (!isVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.verifyEmailNotVerified)),
        );
      }
      // (لو اتحقق، الـ StreamBuilder في main.dart هيتولى الباقي)
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // (هنجيب الترجمة)

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.verifyEmailTitle), // (ترجمة)
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.mark_email_read_outlined, size: 100, color: Colors.purple),
              const SizedBox(height: 24),
              Text(
                l10n.verifyEmailSent, // (ترجمة)
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                FirebaseAuth.instance.currentUser?.email ?? '...',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.verifyEmailInstructions, // (ترجمة)
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle),
                  label: Text(l10n.verifyEmailButtonVerified), // (ترجمة)
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: checkVerificationStatus,
                ),

              const SizedBox(height: 24),
              Text(l10n.verifyEmailListening), // (ترجمة)
              const SizedBox(height: 8),
              const CircularProgressIndicator(strokeWidth: 2),

              const SizedBox(height: 32),
              TextButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text(l10n.verifyEmailButtonResend), // (ترجمة)
                onPressed: _canResendEmail ? () => sendVerificationEmail() : null,
              ),
              TextButton(
                child: Text(l10n.verifyEmailLogout), // (ترجمة)
                onPressed: () {
                  _timer?.cancel();
                  FirebaseAuth.instance.signOut();
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}