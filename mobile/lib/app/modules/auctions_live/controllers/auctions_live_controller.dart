import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class AuctionsLiveController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final isLoading = true.obs;
  final activeAuctions = <Map<String, dynamic>>[].obs;

  final searchQuery = ''.obs;

  List<Map<String, dynamic>> get filteredAuctions {
    if (searchQuery.value.isEmpty) {
      return activeAuctions;
    }
    return activeAuctions.where((auction) {
      final name = (auction['name'] ?? '').toString().toLowerCase();
      final query = searchQuery.value.toLowerCase();
      return name.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchActiveAuctions();
  }

  Future<void> fetchActiveAuctions() async {
    isLoading.value = true;
    try {
      final auctions = await _authService.fetchLiveAuctions();
      activeAuctions.assignAll(auctions);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load live auctions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void openAuction(String slug, String name) {
    Get.toNamed(Routes.LIVE_AUCTION_DETAIL, arguments: {'slug': slug, 'name': name});
  }
}
