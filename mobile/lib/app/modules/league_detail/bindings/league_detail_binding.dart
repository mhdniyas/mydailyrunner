import 'package:get/get.dart';
import '../controllers/league_detail_controller.dart';

class LeagueDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeagueDetailController>(
      () => LeagueDetailController(),
    );
  }
}
