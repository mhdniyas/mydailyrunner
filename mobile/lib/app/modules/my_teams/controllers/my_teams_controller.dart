import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';

class MyTeamsController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  final isLoading = true.obs;
  final ownedTeams = <dynamic>[].obs;
  final playerTeams = <dynamic>[].obs;
  final requestedTeams = <dynamic>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyTeams();
  }

  Future<void> fetchMyTeams() async {
    try {
      isLoading.value = true;
      final data = await _authService.fetchMyTeams();
      
      ownedTeams.value = data['owned_teams'] ?? [];
      playerTeams.value = data['player_teams'] ?? [];
      requestedTeams.value = data['requested_teams'] ?? [];
    } catch (e) {
      print('Error fetching my teams: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
