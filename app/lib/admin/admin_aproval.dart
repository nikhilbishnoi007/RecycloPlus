import 'package:app/admin/widgets/adminaproval_widget.dart';
import 'package:app/services/database.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminAproval extends StatefulWidget {
  const AdminAproval({super.key});

  @override
  State<AdminAproval> createState() => _AdminAprovalState();
}

class _AdminAprovalState extends State<AdminAproval> {
  String? _approvingId;

  void _showMessage(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red.shade700 : AppData.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<int?> _askPoints() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Give points"),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: "Enter points (e.g. 10)",
            ),
            validator: (value) {
              final pts = int.tryParse(value?.trim() ?? "");
              if (pts == null || pts <= 0) return "Enter a valid number";
              if (pts > 1000) return "Maximum 1000 points";
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext, int.parse(controller.text.trim()));
            },
            child: Text("Approve", style: TextStyle(color: AppData.primary)),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _approve(Map<String, dynamic> data) async {
    final itemId = data['itemId'] as String?;
    final userId = data['userId'] as String?;
    if (itemId == null || userId == null) return;
     final pts = await _askPoints();
     if (pts == null) return;

    setState(() => _approvingId = itemId);
    try {
      await DatabaseMethods().updateRequestStatus(
        itemId: itemId,
        userId: userId,
        status: 'approved',
        pts: pts
      );
      _showMessage("Request approved $pts given");
    } catch (e) {
      debugPrint("Approve error: $e");
      _showMessage("Could not approve. Try again.", isError: true);
    } finally {
      if (mounted) setState(() => _approvingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppData.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text("Admin Aproval", style: AppTextStyles.heading),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Material(
                          elevation: 3.0,
                          borderRadius: BorderRadius.circular(60),
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppData.textDark,
                              borderRadius: BorderRadius.circular(60),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.0),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppData.panel,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: DatabaseMethods().getPendingRequests(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return const Center(child: Text("No requests yet"));
                    }
                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data();
                        return RequestCard(
                          data: data,
                          isLoading: _approvingId == data['itemId'],
                          onApprove: () => _approve(data),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
