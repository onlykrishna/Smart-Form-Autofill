import 'package:get/get.dart';
import '../controllers/personal_form_controller.dart';

class PersonalFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PersonalFormController>(() => PersonalFormController());
  }
}
