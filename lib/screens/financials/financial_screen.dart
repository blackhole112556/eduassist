import 'dart:async';
import 'package:almunazzem/screens/financials/payment_form_screen.dart';
import 'package:almunazzem/screens/financials/detailed_financial_log_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/providers/locale_provider.dart';
import 'package:almunazzem/widgets/my_drawer.dart';
import 'package:intl/intl.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';

class FinancialScreen extends StatefulWidget {
  const FinancialScreen({super.key});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen> with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  // --- دالة بناء الأزرار (مترجمة) ---
  Widget _buildActionButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _ActionCard(
          title: l10n.homeActionPayment, // (ترجمة)
          icon: Icons.add_card,
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (ctx) => const PaymentFormScreen(),
            ));
          },
        ),
        _ActionCard(
          title: l10n.financialsDetailedLog, // (ترجمة)
          icon: Icons.receipt_long,
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (ctx) => const DetailedFinancialLogScreen(),
            ));
          },
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {

        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
          drawer: const MyDrawer(),
          appBar: AppBar(
            title: Text(l10n.tabFinancials), // (ترجمة)
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _MonthlyTotalCard(
                currentUserId: currentUserId,
                primaryColor: themeProvider.primaryColor,
              ),
              const SizedBox(height: 32),
              _buildActionButtons(context),
            ],
          ),
        );
      },
    );
  }
}


// --- 1. الكارت الذكي اللي فيه "العين السحرية" (مترجم) ---
class _MonthlyTotalCard extends StatefulWidget {
  final String currentUserId;
  final Color primaryColor;

  const _MonthlyTotalCard({
    required this.currentUserId,
    required this.primaryColor,
  });

  @override
  State<_MonthlyTotalCard> createState() => _MonthlyTotalCardState();
}

class _MonthlyTotalCardState extends State<_MonthlyTotalCard> {
  bool _isObscured = true;
  Timer? _autoHideTimer;

  @override
  void dispose() {
    _autoHideTimer?.cancel();
    super.dispose();
  }

  void _toggleVisibility() {
    _autoHideTimer?.cancel();

    setState(() {
      _isObscured = !_isObscured;
    });

    if (!_isObscured) {
      final duration = Provider.of<ThemeProvider>(context, listen: false).obscureDelay;
      _autoHideTimer = Timer(Duration(seconds: duration), () {
        if (mounted) {
          setState(() {
            _isObscured = true;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    final currentLocale = Provider.of<LocaleProvider>(context).locale.languageCode;
    final monthName = DateFormat.MMMM(currentLocale).format(now);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('payments')
          .where('userId', isEqualTo: widget.currentUserId)
          .where('paymentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('paymentDate', isLessThan: Timestamp.fromDate(endOfMonth))
          .snapshots(),
      builder: (context, snapshot) {

        double total = 0.0;
        bool isLoading = snapshot.connectionState == ConnectionState.waiting;

        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            total += (doc.data() as Map<String, dynamic>)['amount'] ?? 0.0;
          }
        }

        return Card(
          elevation: 4.0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.financialsMonthlyTotal(monthName), // (ترجمة)
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ),
                    IconButton(
                      icon: Icon(_isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: _toggleVisibility,
                      color: Colors.grey,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (isLoading)
                  const CircularProgressIndicator()
                else
                  Text(
                    _isObscured ? '****' : l10n.financialsTotalCurrency(total.toStringAsFixed(2)), // (ترجمة)
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: widget.primaryColor,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}


// --- (Widget مساعد زي بتاع شاشة "الرئيسية") ---
class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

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