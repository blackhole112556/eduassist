import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/locale_provider.dart';

class AddScheduleItemScreen extends StatefulWidget {
  final DocumentSnapshot? scheduleDoc;

  const AddScheduleItemScreen({
    super.key,
    this.scheduleDoc,
  });

  @override
  State<AddScheduleItemScreen> createState() => _AddScheduleItemScreenState();
}

class _AddScheduleItemScreenState extends State<AddScheduleItemScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isLoadingGroups = true;
  List<DocumentSnapshot> _groups = [];
  String? _selectedGroupId;
  String? _selectedGroupTitle;

  // --- (التعديل الكبير هنا) ---
  int? _selectedDayOfWeek; // (بقى رقم من 1 لـ 7)
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  Duration _calculatedDuration = Duration.zero;
  // --- (شيلنا _selectedDate) ---

  bool _isSaving = false;
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  bool get _isEditing => widget.scheduleDoc != null;

  // (جديد) هنجيب الترجمة بدري عشان الدوال)
  late AppLocalizations _l10n;
  @override
  void didChangeDependencies() {
    _l10n = AppLocalizations.of(context)!;
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    _fetchGroupsAndFillData();
  }

  Future<void> _fetchGroupsAndFillData() async {
    // (هنا بنجيب المجموعات ونملى الفورم لو "تعديل")
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('groups')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('groupName')
          .get();
      if (mounted) {
        setState(() {
          _groups = snapshot.docs;
          _isLoadingGroups = false;
        });
      }

      if (_isEditing) {
        final data = widget.scheduleDoc!.data() as Map<String, dynamic>;
        _selectedGroupId = data['groupId'];
        _selectedGroupTitle = data['title'];
        final start = (data['startTime'] as Timestamp).toDate();
        final end = (data['endTime'] as Timestamp).toDate();

        setState(() {
          _selectedDayOfWeek = data['dayOfWeek']; // (بقينا بنجيب اليوم)
          _startTime = TimeOfDay.fromDateTime(start);
          _endTime = TimeOfDay.fromDateTime(end);
          _updateDuration();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_l10n.errorLoadingGroups)),
        );
      }
    }
  }

  // --- (شيلنا _pickDate) ---

  Future<void> _pickStartTime() async {
    final pickedTime = await showTimePicker(
        context: context, initialTime: _startTime ?? TimeOfDay.now()
    );
    if (pickedTime != null) {
      setState(() {
        _startTime = pickedTime;
        _updateDuration();
      });
    }
  }

  Future<void> _pickEndTime() async {
    final pickedTime = await showTimePicker(
        context: context, initialTime: _endTime ?? TimeOfDay.now()
    );
    if (pickedTime != null) {
      setState(() {
        _endTime = pickedTime;
        _updateDuration();
      });
    }
  }

  void _updateDuration() {
    // (مبقناش محتاجين التاريخ)
    if (_startTime != null && _endTime != null) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day, _startTime!.hour, _startTime!.minute);
      final end = DateTime(now.year, now.month, now.day, _endTime!.hour, _endTime!.minute);
      setState(() {
        _calculatedDuration = end.difference(start);
      });
    } else {
      setState(() {
        _calculatedDuration = Duration.zero;
      });
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return _l10n.gradeFormEsteemError;
    if (duration.inMinutes == 0) return '...';

    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    // (لسه هنترجم "س" و "د")
    String result = '';
    if (hours > 0) result += '$hours س ';
    if (minutes > 0) result += '$minutes د';
    return result.trim();
  }

  Future<void> _saveSchedule() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    // (غيرنا الشرط)
    if (_selectedDayOfWeek == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scheduleFormErrorFillFields)),
      );
      return;
    }

    // (مبقناش محتاجين تاريخ)
    final now = DateTime.now();
    final startDateTime = DateTime(now.year, now.month, now.day, _startTime!.hour, _startTime!.minute);
    final endDateTime = DateTime(now.year, now.month, now.day, _endTime!.hour, _endTime!.minute);

    if (_calculatedDuration.isNegative) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scheduleFormErrorTime)),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // (مبقناش محتاجين نشيك على التضارب هنا، لأننا بنحفظ باليوم)

      final scheduleData = {
        'title': _selectedGroupTitle,
        'groupId': _selectedGroupId,
        'dayOfWeek': _selectedDayOfWeek, // (بقينا بنحفظ اليوم)
        'startTime': Timestamp.fromDate(startDateTime), // (بنحفظ الوقت بس)
        'endTime': Timestamp.fromDate(endDateTime),   // (بنحفظ الوقت بس)
        'userId': currentUserId,
      };

      if (_isEditing) {
        await widget.scheduleDoc!.reference.update(scheduleData);
      } else {
        await FirebaseFirestore.instance.collection('schedules').add(scheduleData);
      }

      if (mounted) {
        Navigator.of(context).pop();
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
        );
      }
      setState(() => _isSaving = false);
    }
  }

  String _formatTime(BuildContext context, TimeOfDay? time) {
    if (time == null) return '...';
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm(AppLocalizations.of(context)!.localeName).format(dt);
  }

  Widget _buildGroupDropdown(AppLocalizations l10n) {
    if (_isLoadingGroups) {
      return const ListTile(
        title: Text('...'),
        leading: CircularProgressIndicator(),
      );
    }
    if (_groups.isEmpty) {
      return ListTile(
        title: Text(l10n.groupsNoGroups),
        leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      );
    }

    return DropdownButtonFormField<String>(
      value: _selectedGroupId,
      hint: Text(l10n.gradeFormSelectGroupHint),
      isExpanded: true,
      items: _groups.map((doc) {
        final groupName = (doc.data() as Map<String, dynamic>)['groupName'] ?? '...';
        return DropdownMenuItem<String>(
          value: doc.id,
          child: Text(groupName, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: (newValue) {
        setState(() {
          _selectedGroupId = newValue;
          // (Auto-fill title with group name)
          _selectedGroupTitle = (_groups
              .firstWhere((doc) => doc.id == newValue)
              .data() as Map<String, dynamic>)['groupName'];
        });
      },
      validator: (value) => value == null ? l10n.gradeFormSelectGroupValidator : null,
      decoration: InputDecoration(
        labelText: l10n.scheduleFormGroup,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.group_work_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // (جديد: قايمة الأيام المترجمة)
    final List<String> weekDays = [
      l10n.daySat, l10n.daySun, l10n.dayMon, l10n.dayTue,
      l10n.dayWed, l10n.dayThu, l10n.dayFri
    ];
    // (الـ Map بتاع فايربيز: 6=السبت, 7=الأحد, 1=الاثنين...)
    final List<int> weekDayMap = [6, 7, 1, 2, 3, 4, 5];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.scheduleFormTitleEdit : l10n.scheduleFormTitleAdd),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.scheduleFormGroup,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildGroupDropdown(l10n),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            l10n.scheduleFormTime,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),

                        // --- (الـتـعـديـل هـنـا) ---
                        // (شيلنا التاريخ وحطينا قايمة الأيام)
                        DropdownButtonFormField<int>(
                          value: _selectedDayOfWeek,
                          hint: Text(l10n.scheduleFormDayOfWeek),
                          items: List.generate(7, (index) {
                            return DropdownMenuItem<int>(
                              value: weekDayMap[index], // (القيمة هي 6, 7, 1, 2...)
                              child: Text(weekDays[index]), // (النص هو السبت، الأحد، ...)
                            );
                          }),
                          onChanged: (newValue) {
                            setState(() {
                              _selectedDayOfWeek = newValue;
                            });
                          },
                          validator: (value) => value == null ? l10n.scheduleFormDayOfWeek : null,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.calendar_view_week_outlined),
                            border: UnderlineInputBorder(),
                          ),
                        ),
                        // --- (نهاية التعديل) ---

                        const SizedBox(height: 8),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.access_time_outlined),
                          title: Text(l10n.scheduleFormStartTime),
                          subtitle: Text(_formatTime(context, _startTime)),
                          onTap: _pickStartTime,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.access_time_filled_outlined),
                          title: Text(l10n.scheduleFormEndTime),
                          subtitle: Text(_formatTime(context, _endTime)),
                          onTap: _pickEndTime,
                        ),

                        if (_calculatedDuration.inMinutes != 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Chip(
                              label: Text(
                                l10n.scheduleFormDuration(_formatDuration(_calculatedDuration)),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: _calculatedDuration.isNegative
                                  ? Colors.red[100]
                                  : Colors.green[100],
                              avatar: Icon(
                                _calculatedDuration.isNegative
                                    ? Icons.error_outline
                                    : Icons.check_circle_outline,
                                color: _calculatedDuration.isNegative
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                if (_isSaving)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _saveSchedule,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(_isEditing ? l10n.editSaveButton : l10n.saveButton),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}