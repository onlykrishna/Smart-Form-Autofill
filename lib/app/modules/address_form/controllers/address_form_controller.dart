import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/address_model.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/autofill_service.dart';

class AddressFormController extends GetxController {
  final DatabaseService _db = DatabaseService.to;
  final AutofillService _autofill = AutofillService.to;

  final addressLine1Controller = TextEditingController();
  final addressLine2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final countryController = TextEditingController();

  final addressLine1Focus = FocusNode();
  final addressLine2Focus = FocusNode();
  final cityFocus = FocusNode();
  final stateFocus = FocusNode();
  final postalFocus = FocusNode();
  final countryFocus = FocusNode();

  final formKey = GlobalKey<FormState>();

  final RxBool isSaving = false.obs;
  final RxString selectedAddressType = 'home'.obs;

  final addressTypes = ['home', 'work', 'shipping', 'billing'];

  AddressModel? _editingAddress;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is AddressModel) {
      _loadFromAddress(Get.arguments as AddressModel);
    }
  }

  void _loadFromAddress(AddressModel a) {
    _editingAddress = a;
    addressLine1Controller.text = a.addressLine1;
    addressLine2Controller.text = a.addressLine2;
    cityController.text = a.city;
    stateController.text = a.state;
    postalCodeController.text = a.postalCode;
    countryController.text = a.country;
    selectedAddressType.value = a.addressType;
  }

  void selectAddressType(String type) => selectedAddressType.value = type;

  Future<void> saveForm() async {
    if (!formKey.currentState!.validate()) return;
    try {
      isSaving.value = true;
      final now = DateTime.now();
      final address = AddressModel(
        id: _editingAddress?.id,
        addressLine1: addressLine1Controller.text.trim(),
        addressLine2: addressLine2Controller.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        postalCode: postalCodeController.text.trim(),
        country: countryController.text.trim(),
        addressType: selectedAddressType.value,
        createdAt: _editingAddress?.createdAt ?? now,
        updatedAt: now,
        usageCount: (_editingAddress?.usageCount ?? 0) + 1,
      );

      if (_editingAddress?.id != null) {
        await _db.updateAddress(address);
      } else {
        await _db.insertAddress(address);
      }

      await _autofill.recordFormSave({
        'city': address.city,
        'state': address.state,
        'country': address.country,
      });

      Get.snackbar('Saved', 'Address saved successfully',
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
    addressLine1Controller.clear();
    addressLine2Controller.clear();
    cityController.clear();
    stateController.clear();
    postalCodeController.clear();
    countryController.clear();
    selectedAddressType.value = 'home';
    _editingAddress = null;
    formKey.currentState?.reset();
  }

  @override
  void onClose() {
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    countryController.dispose();
    addressLine1Focus.dispose();
    addressLine2Focus.dispose();
    cityFocus.dispose();
    stateFocus.dispose();
    postalFocus.dispose();
    countryFocus.dispose();
    super.onClose();
  }
}
