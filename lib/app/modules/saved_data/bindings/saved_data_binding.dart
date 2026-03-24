import 'package:get/get.dart';
import '../controllers/saved_data_controller.dart';

class SavedDataBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SavedDataController>(() => SavedDataController());
  }
}
