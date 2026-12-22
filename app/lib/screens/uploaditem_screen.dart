import 'dart:io';

import 'package:app/services/database.dart';
import 'package:app/services/upload_image.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:app/widgets/uploaditem_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class UploadItemScreen extends StatefulWidget {
  final String category;
  final String itemid;
  final String userName;
  final String userId;
  const UploadItemScreen({
    super.key,
    required this.category,
    required this.itemid,
    required this.userId,
    required this.userName,
  });

  @override
  State<UploadItemScreen> createState() => _UploadItemScreenState();
}

class _UploadItemScreenState extends State<UploadItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _quantityController = TextEditingController();
  bool _isSubmitting = false;

  File? slectedImage;
  void _pickImage(ImageSource source) async {
    XFile? xfile = await ImagePicker().pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1080,
    );
    if (xfile != null) {
      setState(() => slectedImage = File(xfile.path));
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text("Take a photo"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text("Choose from gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String msg, {bool isError = true}) {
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

  Future<void> _uploadRequest() async {
    setState(() => _isSubmitting = true);
    try {
      final imageUrl = await UploadImage.uploadImage(slectedImage!);
      Map<String, dynamic> itemInfoMap = {
        "itemId": widget.itemid,
        "userId": widget.userId,
        "userName": widget.userName,
        "category": widget.category,
        "Image": imageUrl,
        "Address": _addressController.text,
        "Quantity": double.parse(_quantityController.text.trim()),
        "status": "pending",
        "pointsEarned":0,
        "createdAt": FieldValue.serverTimestamp(),
      };
      await DatabaseMethods().addUserUploadItem(
        widget.userId,
        itemInfoMap,
        widget.itemid,
      );
      await DatabaseMethods().addAdminItems(itemInfoMap, widget.itemid);
      if (!mounted) return;
      _showMessage("Request submitted successfully", isError: false);
      Navigator.pop(context);
    } catch (e, st) {
      debugPrint("Upload error: $e");
      debugPrint("$st");
      _showMessage("Error: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _quantityController.dispose();
    super.dispose();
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
                    Text("Upload Item", style: AppTextStyles.heading),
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _showImageOptions,
                          child: Container(
                            height: 180,
                            width: 180,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.black26,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: slectedImage == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt_outlined,
                                        size: 36,
                                        color: AppData.primary,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        "Add photo",
                                        style: TextStyle(
                                          color: Colors.black54,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Image.file(
                                      slectedImage!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppInputField(
                              controller: _addressController,
                              label: "Enter your Address",
                              hint: "House no, street, area, city",
                              icon: Icons.location_on_outlined,
                              maxLines: 3,
                              validator: (value) {
                                if (value == null || value.trim().length < 10) {
                                  return "Enter your full address";
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 20),
                            AppInputField(
                              controller: _quantityController,
                              label: "Enter Weight (kg)",
                              hint: "e.g. 2.5",
                              icon: Icons.scale_rounded,
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (value) {
                                final weight = double.tryParse(
                                  value?.trim() ?? "",
                                );
                                if (weight == null || weight <= 0) {
                                  return "Enter a valid weight";
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () {
                                  if (slectedImage == null) {
                                    _showMessage(
                                      "Please add a photo of the waste",
                                    );
                                    return;
                                  }
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  _uploadRequest();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppData.primary,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: _isSubmitting
                              ? SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text("Submit Request"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
