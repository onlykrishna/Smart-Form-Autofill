import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/autofill_service.dart';

class PersonalFormController extends GetxController {
  final DatabaseService _db = DatabaseService.to;
  final AutofillService _autofill = AutofillService.to;

  // Controllers
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final occupationController = TextEditingController();
  final orgController = TextEditingController();

  // Focus nodes (chain them for Tab key navigation)
  final firstNameFocus = FocusNode();
  final lastNameFocus = FocusNode();
  final emailFocus = FocusNode();
  final phoneFocus = FocusNode();
  final dobFocus = FocusNode();
  final occupationFocus = FocusNode();
  final orgFocus = FocusNode();

  final formKey = GlobalKey<FormState>();

  final RxBool isSaving = false.obs;
  final RxBool autofillEnabled = true.obs;

  // The user being edited (if navigated with a UserModel argument)
  UserModel? _editingUser;

  @override
  void onInit() {
    super.onInit();
    autofillEnabled.value = _autofill.isEnabled.value;

    // Pre-fill if a UserModel was passed as a navigation argument
    if (Get.arguments is UserModel) {
      _loadFromUser(Get.arguments as UserModel);
    }
  }

  void _loadFromUser(UserModel user) {
    _editingUser = user;
    firstNameController.text = user.firstName;
    lastNameController.text = user.lastName;
    emailController.text = user.email;
    phoneController.text = user.phone;
    occupationController.text = user.occupation ?? '';
    orgController.text = user.organization ?? '';
  }

  void toggleAutofill() {
    autofillEnabled.value = !autofillEnabled.value;
    _autofill.setEnabled(autofillEnabled.value);
    Get.snackbar(
      autofillEnabled.value ? 'Autofill Enabled' : 'Autofill Disabled',
      autofillEnabled.value
          ? 'Smart suggestions are now active'
          : 'Suggestions turned off',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: autofillEnabled.value
          ? const Color(0xFF1565C0)
          : Colors.grey.shade700,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
    );
  }

  /// Called when a suggestion is selected — autofills the field
  /// and optionally chains to the next field.
  void onFieldSuggestionSelected(String fieldName, String value) {
    switch (fieldName) {
      case 'first_name':
        firstNameController.text = value;
        lastNameFocus.requestFocus();
        break;
      case 'last_name':
        lastNameController.text = value;
        emailFocus.requestFocus();
        break;
      case 'email':
        emailController.text = value;
        phoneFocus.requestFocus();
        break;
      case 'phone':
        phoneController.text = value;
        dobFocus.requestFocus();
        break;
      case 'occupation':
        occupationController.text = value;
        orgFocus.requestFocus();
        break;
    }
  }

  Future<void> saveForm() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isSaving.value = true;

      final now = DateTime.now();
      final user = UserModel(
        id: _editingUser?.id,
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim().toLowerCase(),
        phone: phoneController.text.trim(),
        occupation: occupationController.text.trim(),
        organization: orgController.text.trim(),
        createdAt: _editingUser?.createdAt ?? now,
        updatedAt: now,
        usageCount: (_editingUser?.usageCount ?? 0) + 1,
      );

      if (_editingUser != null && _editingUser!.id != null) {
        await _db.updateUser(user);
      } else {
        await _db.insertUser(user);
      }

      // Record field history for future suggestions
      await _autofill.recordFormSave({
        'first_name': user.firstName,
        'last_name': user.lastName,
        'email': user.email,
        'phone': user.phone,
        'occupation': user.occupation ?? '',
      });

      Get.snackbar(
        'Saved',
        '${user.fullName} saved to database',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2E7D32),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        duration: const Duration(seconds: 3),
      );

      clearForm();
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
    } finally {
      isSaving.value = false;
    }
  }

  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
    phoneController.clear();
    dobController.clear();
    occupationController.clear();
    orgController.clear();
    _editingUser = null;
    formKey.currentState?.reset();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    occupationController.dispose();
    orgController.dispose();
    firstNameFocus.dispose();
    lastNameFocus.dispose();
    emailFocus.dispose();
    phoneFocus.dispose();
    dobFocus.dispose();
    occupationFocus.dispose();
    orgFocus.dispose();
    super.onClose();
  }
}
