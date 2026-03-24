import 'package:get/get.dart';
import '../data/services/database_service.dart';
import '../data/services/autofill_service.dart';
import '../data/services/settings_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // DatabaseService is already registered in main.dart via Get.putAsync
    // Register services that need to be available app-wide
    Get.lazyPut<AutofillService>(() => AutofillService(), fenix: true);
    Get.lazyPut<SettingsService>(() => SettingsService(), fenix: true);
  }
}
