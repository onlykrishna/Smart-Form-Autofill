import 'package:get/get.dart';
import 'package:smart_autofill/app/data/models/user_model.dart';
import 'package:smart_autofill/app/data/services/autofill_service.dart';
import 'package:smart_autofill/app/data/services/database_service.dart';
import 'package:smart_autofill/app/routes/app_routes.dart';

class HomeController extends GetxController {
  final DatabaseService _db = DatabaseService.to;
  final AutofillService _autofill = AutofillService.to;

  final RxList<UserModel> recentUsers = <UserModel>[].obs;
  final RxMap<String, int> stats = <String, int>{}.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final users = await _db.getAllUsers();
      recentUsers.value = users.take(3).toList();
      final s = await _db.getAppStats();
      stats.value = s;
    } finally {
      isLoading.value = false;
    }
  }

  void navigateTo(String route) => Get.toNamed(route);

  Future<void> quickFillPersonalForm(UserModel user) async {
    await _db.incrementUserUsage(user.id!);
    Get.toNamed(AppRoutes.personalForm, arguments: user);
  }

  bool get autofillEnabled => _autofill.isEnabled.value;
}
