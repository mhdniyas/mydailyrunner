import 'package:get/get.dart';

import '../controllers/auctions_live_controller.dart';

class AuctionsLiveBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuctionsLiveController>(
      () => AuctionsLiveController(),
    );
  }
}
