import 'package:almunazzem/screens/financials/payment_form_screen.dart'; // (ده الفورم اللي عملناله "إعادة تسمية")
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

class DetailedFinancialLogScreen extends StatefulWidget {
  const DetailedFinancialLogScreen({super.key});

  @override
  State<DetailedFinancialLogScreen> createState() => _DetailedFinancialLogScreenState();
}

class _DetailedFinancialLogScreenState extends State<DetailedFinancialLogScreen> {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  // 1. متغيرات "الحالة" للفلترة
  DateTime? _startDate;
  DateTime? _endDate;
  double _totalForRange = 0.0; // (الإجمالي للفترة المحددة)

  // 2. دالة فتح "منتقي التاريخ"
  Future<void> _pickDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (pickedRange != null) {
      setState(() {
        _startDate = pickedRange.start;
        // (عشان نخلي البحث شامل لآخر اليوم)
        _endDate = DateTime(
            pickedRange.end.year,
            pickedRange.end.month,
            pickedRange.end.day,
            23, 59, 59
        );
        _totalForRange = 0.0; // (صفر العداد عشان يتحسب من جديد)
      });
    }
  }

  // 3. دالة بناء "الـ Stream"
  Stream<QuerySnapshot> _buildStream() {
    // (لو مختارش تاريخ، هات آخر 50 عملية)
    if (_startDate == null || _endDate == null) {
      return FirebaseFirestore.instance
          .collection('payments')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('paymentDate', descending: true)
          .limit(50)
          .snapshots();
    }

    // (لو اختار تاريخ، فلتر بيه)
    return FirebaseFirestore.instance
        .collection('payments')
        .where('userId', isEqualTo: currentUserId)
        .where('paymentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(_startDate!))
        .where('paymentDate', isLessThanOrEqualTo: Timestamp.fromDate(_endDate!))
        .orderBy('paymentDate', descending: true)
        .snapshots();
  }

  // 4. دالة عرض التاريخ (أو رسالة افتراضية)
  String _getDateRangeText() {
    final format = DateFormat.yMd('ar');
    if (_startDate == null || _endDate == null) {
      return 'آخر 50 عملية';
    }
    return '${format.format(_startDate!)} - ${format.format(_endDate!)}';
  }

  // 5. دالة تأكيد الحذف
  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد من حذف هذه الدفعة؟'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  // 6. دالة فتح شاشة التعديل
  void _navigateToEditScreen(DocumentSnapshot paymentDoc) {
    Navigator.of(context).push(MaterialPageRoute(
      // (بنفتح "الفورم" بس بنبعتله الداتا)
      builder: (ctx) => PaymentFormScreen(paymentDoc: paymentDoc),
    ));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('السجل المالي التفصيلي'),
        // (شيلنا الزرار من هنا)
      ),
      body: Column(
        children: [
          // --- (ده كارت التاريخ "الأشيك") ---
          Card(
            margin: const EdgeInsets.all(8.0),
            elevation: 2.0,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              leading: Icon(Icons.calendar_month_outlined, color: Theme.of(context).primaryColor, size: 40),
              title: Text(_getDateRangeText(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              subtitle: Text(
                'الإجمالي: ${_totalForRange.toStringAsFixed(2)} ج',
                style: const TextStyle(fontSize: 16, color: Colors.green),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit_calendar),
                tooltip: 'تغيير الفترة',
                onPressed: _pickDateRange, // (الزرار بقى هنا)
              ),
            ),
          ),

          // --- (قايمة الدفعات) ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('لا توجد دفعات في هذه الفترة.'));
                }

                final docs = snapshot.data!.docs;

                // (حساب الإجمالي "بعد" البناء عشان نصلح إيرور)
                double newTotal = 0.0;
                for (var doc in docs) {
                  newTotal += (doc.data() as Map<String, dynamic>)['amount'] ?? 0.0;
                }
                if (newTotal != _totalForRange) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if(mounted) {
                      setState(() {
                        _totalForRange = newTotal;
                      });
                    }
                  });
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final date = (data['paymentDate'] as Timestamp).toDate();
                    final amount = data['amount'] ?? 0.0;

                    // --- (استخدام Slidable) ---
                    return Slidable(
                      key: Key(doc.id),

                      // اتجاه الحذف (يمين)
                      startActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            autoClose: false,
                            onPressed: (ctx) async {
                              bool confirmed = await _showDeleteConfirmationDialog(context);
                              if (confirmed) {
                                doc.reference.delete();
                              }
                              Slidable.of(ctx)?.close();
                            },
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            icon: Icons.delete,
                            label: 'حذف',
                          ),
                        ],
                      ),

                      // اتجاه التعديل (شمال)
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            autoClose: false,
                            onPressed: (ctx) {
                              _navigateToEditScreen(doc);
                              Slidable.of(ctx)?.close();
                            },
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            icon: Icons.edit,
                            label: 'تعديل',
                          ),
                        ],
                      ),

                      // الكارت الأشيك
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green[100],
                            child: Icon(
                              Icons.monetization_on_outlined,
                              color: Colors.green[700],
                            ),
                          ),
                          title: Text(
                            data['studentName'] ?? 'طالب غير معروف',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(DateFormat.yMMMEd('ar').format(date)), // التاريخ
                          trailing: Text(
                            '${amount.toStringAsFixed(2)} ج',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}