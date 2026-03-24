import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/autofill_service.dart';

class ContactFormController extends GetxController {
  final DatabaseService _db = DatabaseService.to;
  final AutofillService _autofill = AutofillService.to;

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final websiteController = TextEditingController();
  final noteController = TextEditingController();

  final fullNameFocus = FocusNode();
  final emailFocus = FocusNode();
  final phoneFocus = FocusNode();
  final websiteFocus = FocusNode();
  final noteFocus = FocusNode();

  final formKey = GlobalKey<FormState>();

  final RxBool isSaving = false.obs;
  final RxString nameSplitHint = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fullNameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    final name = fullNameController.text.trim();
    if (name.contains(' ')) {
      final split = AutofillService.splitFullName(name);
      nameSplitHint.value =
          'First: "${split.firstName}"  Last: "${split.lastName}"';
    } else {
      nameSplitHint.value = '';
    }
  }

  Future<void> saveContact() async {
    if (!formKey.currentState!.validate()) return;
    try {
      isSaving.value = true;
      final split = AutofillService.splitFullName(fullNameController.text);
      await _autofill.recordFormSave({
        'first_name': split.firstName,
        'last_name': split.lastName,
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
      });
      Get.snackbar('Saved', 'Contact saved successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2E7D32),
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 10);
      clearForm();
      Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to save: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 10);
    } finally {
      isSaving.value = false;
    }
  }

  void clearForm() {
    fullNameController.clear();
    emailController.clear();
    phoneController.clear();
    websiteController.clear();
    noteController.clear();
    nameSplitHint.value = '';
    formKey.currentState?.reset();
  }

  @override
  void onClose() {
    fullNameController.removeListener(_onNameChanged);
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    websiteController.dispose();
    noteController.dispose();
    fullNameFocus.dispose();
    emailFocus.dispose();
    phoneFocus.dispose();
    websiteFocus.dispose();
    noteFocus.dispose();
    super.onClose();
  }
}
