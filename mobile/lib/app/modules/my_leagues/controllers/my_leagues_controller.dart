import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';

class MyLeaguesController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  final isLoading = true.obs;
  final organizedLeagues = <dynamic>[].obs;
  final playingLeagues = <dynamic>[].obs;
  final requestedLeagues = <dynamic>[].obs;
  final teamOwnerLeagues = <dynamic>[].obs;
  final auctioneerLeagues = <dynamic>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyLeagues();
  }

  Future<void> fetchMyLeagues() async {
    try {
      isLoading.value = true;
      final data = await _authService.fetchMyLeagues();
      
      organizedLeagues.value = data['organized_leagues'] ?? [];
      playingLeagues.value = data['playing_leagues'] ?? [];
      requestedLeagues.value = data['requested_leagues'] ?? [];
      teamOwnerLeagues.value = data['team_owner_leagues'] ?? [];
      auctioneerLeagues.value = data['auctioneer_leagues'] ?? [];
    } catch (e) {
      print('Error fetching my leagues: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
