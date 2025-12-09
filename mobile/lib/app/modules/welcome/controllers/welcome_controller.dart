import 'package:get/get.dart';
import '../../../routes/app_pages.dart';

class WelcomeController extends GetxController {
  
  void toLogin() {
    Get.toNamed(Routes.LOGIN);
  }

  void toRegister() {
    Get.toNamed(Routes.REGISTER); // Will be added to routes
  }
}
