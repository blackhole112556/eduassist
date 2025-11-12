import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import 'package:almunazzem/l10n/generated/app_localizations.dart';
import 'package:almunazzem/providers/locale_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;

  bool _isPasswordObscure = true;
  bool _isConfirmPasswordObscure = true;
  bool _showPasswordIcon = false;
  bool _showConfirmPasswordIcon = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordIconVisibility);
    _confirmPasswordController.addListener(_updateConfirmPasswordIconVisibility);
  }

  void _updatePasswordIconVisibility() {
    if (_passwordController.text.isNotEmpty && !_showPasswordIcon) {
      if(mounted) setState(() => _showPasswordIcon = true);
    } else if (_passwordController.text.isEmpty && _showPasswordIcon) {
      if(mounted) setState(() => _showPasswordIcon = false);
    }
  }

  void _updateConfirmPasswordIconVisibility() {
    if (_confirmPasswordController.text.isNotEmpty && !_showConfirmPasswordIcon) {
      if(mounted) setState(() => _showConfirmPasswordIcon = true);
    } else if (_confirmPasswordController.text.isEmpty && _showConfirmPasswordIcon) {
      if(mounted) setState(() => _showConfirmPasswordIcon = false);
    }
  }


  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.removeListener(_updatePasswordIconVisibility);
    _confirmPasswordController.removeListener(_updateConfirmPasswordIconVisibility);
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _trySignup() async {
    final l10n = AppLocalizations.of(context)!;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    _formKey.currentState?.save();

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = l10n.errorPasswordMismatch;
      });
      return;
    }

    try {
      if(mounted) setState(() { _isLoading = true; _errorMessage = null; });

      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (userCredential.user != null) {
        await userCredential.user!.sendEmailVerification();

        final userId = userCredential.user!.uid;
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'createdAt': Timestamp.now(),
          'userId': userId,
        }, SetOptions(merge: true));

        await userCredential.user!.updateDisplayName(_nameController.text.trim());
      }

      if (mounted) {
        Navigator.of(context).pop();
      }

    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() {
        _errorMessage = e.message ?? l10n.errorGeneric;
        if (e.code == 'email-already-in-use') {
          _errorMessage = l10n.errorEmailInUse;
        } else if (e.code == 'weak-password') {
          _errorMessage = l10n.errorWeakPassword;
        } else if (e.code == 'invalid-email') {
          _errorMessage = l10n.errorInvalidEmail;
        }
        _isLoading = false;
      });
    } catch (e) {
      if(mounted) setState(() {
        _errorMessage = l10n.errorGeneric;
        _isLoading = false;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      if (mounted) setState(() { _isGoogleLoading = true; _errorMessage = null; });

      await GoogleSignIn().signOut();
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (mounted) setState(() => _isGoogleLoading = false);
        return;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      if (userCredential.additionalUserInfo?.isNewUser == true && userCredential.user != null) {
        final user = userCredential.user!;
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': user.displayName ?? 'مستخدم جوجل',
          'email': user.email,
          'createdAt': Timestamp.now(),
          'userId': user.uid,
        }, SetOptions(merge: true));
      }

      if (mounted) setState(() => _isGoogleLoading = false);

      if (mounted) Navigator.of(context).pop();

    } catch (e) {
      if (mounted) setState(() {
        _errorMessage = l10n.errorGeneric;
        _isGoogleLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.signupTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextButton(
              onPressed: () {
                if (localeProvider.locale.languageCode == 'ar') {
                  localeProvider.setLocale(const Locale('en'));
                } else {
                  localeProvider.setLocale(const Locale('ar'));
                }
              },
              child: Text(
                localeProvider.locale.languageCode == 'ar' ? 'EN' : 'AR',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // --- (جديد) 2. إضافة الأيقونة ---
                Image.asset(
                  'assets/images/app_logo.png',
                  height: 80,
                  width: 80,
                  color: Theme.of(context).primaryColor, // (هتتلون بلون التطبيق)
                ),
                const SizedBox(height: 24),
                // --- (نهاية الإضافة) ---

                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.nameHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.studentFormNameValidator;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: l10n.emailHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return l10n.errorInvalidEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _isPasswordObscure,
                  decoration: InputDecoration(
                    labelText: l10n.passwordHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: _showPasswordIcon ? IconButton(
                      icon: Icon(_isPasswordObscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _isPasswordObscure = !_isPasswordObscure),
                    ) : null,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 6) {
                      return l10n.changePasswordErrorShort;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _isConfirmPasswordObscure,
                  decoration: InputDecoration(
                    labelText: l10n.confirmPasswordHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: _showConfirmPasswordIcon ? IconButton(
                      icon: Icon(_isConfirmPasswordObscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _isConfirmPasswordObscure = !_isConfirmPasswordObscure),
                    ) : null,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.changePasswordErrorConfirm;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),

                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _trySignup,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(l10n.signupButton),
                  ),
                const SizedBox(height: 12),

                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('أو'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 12),

                if (_isGoogleLoading)
                  const CircularProgressIndicator()
                else
                  OutlinedButton.icon(
                    icon: Image.asset('assets/images/google_logo.png', height: 24, width: 24),
                    label: const Text('المتابعة باستخدام جوجل'),
                    onPressed: _signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),

                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.haveAccountLink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}