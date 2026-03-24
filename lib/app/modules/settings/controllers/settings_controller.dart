import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/settings_service.dart';
import '../../../data/services/database_service.dart';

class SettingsController extends GetxController {
  final SettingsService _settings = SettingsService.to;
  final DatabaseService _db = DatabaseService.to;

  SettingsService get settings => _settings;

  Future<void> clearAllData() async {
    final confirmed = await Get.dialog<bool>(AlertDialog(
      title: const Text('Clear All Data'),
      content: const Text(
          'This will permanently delete all saved profiles, addresses, and suggestion history. This cannot be undone.'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel')),
        TextButton(
          onPressed: () => Get.back(result: true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Clear All'),
        ),
      ],
    ));

    if (confirmed == true) {
      await _db.clearAllUserData();
      Get.snackbar('Cleared', 'All data has been deleted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.grey.shade800,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 10);
    }
  }

  Future<void> resetSettings() async {
    await _settings.resetAll();
    Get.snackbar('Reset', 'Settings restored to defaults',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 10);
  }
}
