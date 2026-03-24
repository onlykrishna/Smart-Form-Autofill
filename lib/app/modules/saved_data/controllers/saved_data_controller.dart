import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_autofill/app/data/models/address_model.dart';
import 'package:smart_autofill/app/data/models/user_model.dart';
import 'package:smart_autofill/app/data/services/database_service.dart';
import 'package:smart_autofill/app/routes/app_routes.dart';


class SavedDataController extends GetxController {
  final DatabaseService _db = DatabaseService.to;

  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;
  final RxInt selectedTab = 0.obs;
  final RxMap<String, int> stats = <String, int>{}.obs;
  final RxMap<String, int> usageStats = <String, int>{}.obs;

  final searchController = TextEditingController();

  List<UserModel> get filteredUsers {
    final q = searchQuery.value.toLowerCase();
    if (q.isEmpty) return users;
    return users
        .where((u) =>
            u.fullName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.phone.contains(q))
        .toList();
  }

  List<AddressModel> get filteredAddresses {
    final q = searchQuery.value.toLowerCase();
    if (q.isEmpty) return addresses;
    return addresses
        .where((a) =>
            a.city.toLowerCase().contains(q) ||
            a.state.toLowerCase().contains(q) ||
            a.country.toLowerCase().contains(q) ||
            a.addressLine1.toLowerCase().contains(q))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadAll();
    searchController.addListener(
        () => searchQuery.value = searchController.text);
  }

  Future<void> loadAll() async {
    isLoading.value = true;
    try {
      users.value = await _db.getAllUsers();
      addresses.value = await _db.getAllAddresses();
      stats.value = await _db.getAppStats();
      usageStats.value = await _db.getFieldUsageStats();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteUser(int id) async {
    await _db.deleteUser(id);
    users.removeWhere((u) => u.id == id);
    stats['users'] = (stats['users'] ?? 1) - 1;
    Get.snackbar('Deleted', 'Profile removed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        duration: const Duration(seconds: 2));
  }

  Future<void> deleteAddress(int id) async {
    await _db.deleteAddress(id);
    addresses.removeWhere((a) => a.id == id);
    Get.snackbar('Deleted', 'Address removed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
        duration: const Duration(seconds: 2));
  }

  void editUser(UserModel user) {
    Get.toNamed(AppRoutes.personalForm, arguments: user);
  }

  void editAddress(AddressModel address) {
    Get.toNamed(AppRoutes.addressForm, arguments: address);
  }

  void autofillFromUser(UserModel user) {
    _db.incrementUserUsage(user.id!);
    Get.toNamed(AppRoutes.personalForm, arguments: user);
  }

  Future<void> clearHistory() async {
    await _db.clearAllHistory();
    Get.snackbar('Cleared', 'Suggestion history cleared',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
