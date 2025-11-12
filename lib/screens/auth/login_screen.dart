import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'signup_screen.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/locale_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;
  bool _isPasswordObscure = true;
  bool _showPasswordIcon = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    _passwordController.addListener(_updatePasswordIconVisibility);
  }

  void _updatePasswordIconVisibility() {
    if (_passwordController.text.isNotEmpty && !_showPasswordIcon) {
      if (mounted) setState(() => _showPasswordIcon = true);
    } else if (_passwordController.text.isEmpty && _showPasswordIcon) {
      if (mounted) setState(() => _showPasswordIcon = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.removeListener(_updatePasswordIconVisibility);
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _tryLogin() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    _formKey.currentState?.save();

    final l10n = AppLocalizations.of(context)!;
    try {
      if (mounted) setState(() { _isLoading = true; _errorMessage = null; });

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() {
        _errorMessage = l10n.errorWrongPassword;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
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
        backgroundColor: Colors.transparent,
        elevation: 0,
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
                  color: Theme.of(context).primaryColor,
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
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // --- (جديد) 1. إضافة الأيقونة ---
                Image.asset(
                  'assets/images/app_logo.png',
                  height: 100,
                  width: 100,
                ),
                const SizedBox(height: 16),
                // --- (نهاية الإضافة) ---

                Text(
                  l10n.appName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: l10n.emailHint,
                              prefixIcon: const Icon(Icons.email),
                              border: const UnderlineInputBorder(),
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
                              prefixIcon: const Icon(Icons.lock),
                              border: const UnderlineInputBorder(),
                              suffixIcon: _showPasswordIcon
                                  ? IconButton(
                                icon: Icon(_isPasswordObscure ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _isPasswordObscure = !_isPasswordObscure),
                              )
                                  : null,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().length < 6) {
                                return l10n.changePasswordErrorShort;
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error), textAlign: TextAlign.center),
                  ),

                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _tryLogin,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: Text(l10n.loginButton),
                  ),
                const SizedBox(height: 12),

                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('أو'), // (لسه هنترجمها)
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
                    label: const Text('المتابعة باستخدام جوجل'), // (لسه هنترجمها)
                    onPressed: _signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),

                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const SignupScreen()));
                  },
                  child: Text(l10n.createAccountLink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}