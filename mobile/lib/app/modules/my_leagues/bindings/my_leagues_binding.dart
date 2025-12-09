import 'package:get/get.dart';
import '../controllers/my_leagues_controller.dart';

class MyLeaguesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyLeaguesController>(
      () => MyLeaguesController(),
    );
  }
}
