import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:almunazzem/providers/theme_provider.dart';
import 'package:almunazzem/widgets/my_drawer.dart';
import 'package:almunazzem/screens/students/students_screen.dart';
import 'package:almunazzem/l10n/generated/app_localizations.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});
  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();

  // --- دوال الـ Firestore ---

  Future<void> _addGroup(BuildContext modalContext) async {
    final l10n = AppLocalizations.of(context)!;
    if (_formKey.currentState!.validate()) {
      final groupName = _groupNameController.text.trim();
      try {
        await FirebaseFirestore.instance.collection('groups').add({
          'groupName': groupName,
          'createdAt': Timestamp.now(),
          'studentCount': 0,
          'userId': currentUserId,
        });
        if (mounted) {
          Navigator.of(modalContext).pop();
          _groupNameController.clear();
        }
      } catch (e) {
        if (mounted) {
          Navigator.of(modalContext).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
          );
        }
      }
    }
  }

  Future<void> _updateGroup(BuildContext modalContext, String groupId) async {
    final l10n = AppLocalizations.of(context)!;
    if (_formKey.currentState!.validate()) {
      final newGroupName = _groupNameController.text.trim();
      try {
        await FirebaseFirestore.instance.collection('groups').doc(groupId).update({
          'groupName': newGroupName,
        });
        if (mounted) {
          Navigator.of(modalContext).pop();
          _groupNameController.clear();
        }
      } catch (e) {
        if (mounted) {
          Navigator.of(modalContext).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
          );
        }
      }
    }
  }

  Future<void> _deleteGroup(String groupId) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await FirebaseFirestore.instance.collection('groups').doc(groupId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deleteConfirmContent(''))), // (محتاجين نعدل دي)
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorSaving}: ${e.toString()}')),
        );
      }
    }
  }

  // --- (جديد) دالة الـ Modal (مترجمة بالكامل) ---
  void _showGroupModal({bool isEditing = false, String? groupId, String? oldName}) {
    // (هنجيب الترجمة من الـ context بتاع الشاشة)
    final l10n = AppLocalizations.of(context)!;

    if (isEditing && oldName != null) {
      _groupNameController.text = oldName;
    } else {
      _groupNameController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) { // (ده context الدايالوج)
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: 20, left: 20, right: 20,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEditing ? l10n.groupsEditTitle : l10n.groupsAddTitle, // (ترجمة)
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _groupNameController,
                  decoration: InputDecoration(
                    labelText: l10n.groupsNameLabel, // (ترجمة)
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.groupsNameValidator : null, // (ترجمة)
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (isEditing && groupId != null) {
                      _updateGroup(ctx, groupId);
                    } else {
                      _addGroup(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(isEditing ? l10n.editSaveButton : l10n.addButton), // (ترجمة)
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {

        // (جبنا الترجمة "جوه" الـ Consumer)
        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
          drawer: const MyDrawer(),
          appBar: AppBar(
            title: Text(l10n.tabGroups),
          ),

          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('groups')
                .where('userId', isEqualTo: currentUserId)
                .orderBy('createdAt', descending: true)
                .snapshots(),

            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text(l10n.errorLoadingGroups)); // (ترجمة)
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text(l10n.groupsNoGroups));
              }

              final groups = snapshot.data!.docs;

              return ListView.builder(
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  final groupData = group.data() as Map<String, dynamic>;
                  final groupName = groupData['groupName'] ?? '...';
                  final studentCount = (groupData['studentCount'] ?? 0).toString();

                  return Slidable(
                    key: Key(group.id),
                    startActionPane: ActionPane(
                      motion: const StretchMotion(),
                      children: [
                        SlidableAction(
                          autoClose: false,
                          onPressed: (context) async {
                            bool confirmed = await showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                final l10nDialog = AppLocalizations.of(context)!;
                                return AlertDialog(
                                  title: Text(l10nDialog.deleteConfirmTitle),
                                  content: Text(l10nDialog.deleteConfirmContent(groupName)),
                                  actions: <Widget>[
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: Text(l10nDialog.cancelButton),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                                      onPressed: () => Navigator.of(context).pop(true),
                                      child: Text(l10nDialog.deleteButtonDelete),
                                    ),
                                  ],
                                );
                              },
                            ) ?? false;

                            if (confirmed) {
                              _deleteGroup(group.id);
                            }
                            Slidable.of(context)?.close();
                          },
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: l10n.deleteButtonDelete,
                        ),
                      ],
                    ),
                    endActionPane: ActionPane(
                      motion: const StretchMotion(),
                      children: [
                        SlidableAction(
                          autoClose: false,
                          onPressed: (context) {
                            _showGroupModal(
                              isEditing: true,
                              groupId: group.id,
                              oldName: groupName,
                            );
                            Slidable.of(context)?.close();
                          },
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          icon: Icons.edit,
                          label: l10n.editButton,
                        ),
                      ],
                    ),
                    child: ListTile(
                      title: Text(groupName),
                      subtitle: Text(l10n.groupsStudentCount(studentCount)), // (ترجمة)
                      leading: const Icon(Icons.group_work),
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (ctx) => StudentsScreen(
                              groupId: group.id,
                              groupName: groupName
                          ),
                        ));
                      },
                      onLongPress: () {
                        _showGroupModal(
                          isEditing: true,
                          groupId: group.id,
                          oldName: groupName,
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),

          // --- (جديد) 2. الزرار "الأشيك" ---
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: Text(l10n.groupsAddTitle), // (ترجمة)
            onPressed: () {
              _showGroupModal();
            },
          ),
          // --- (نهاية التعديل) ---
        );
      },
    );
  }
}