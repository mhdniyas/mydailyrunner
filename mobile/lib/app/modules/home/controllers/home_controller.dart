import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final isLoading = false.obs;
  final error = RxnString();
  final user = Rxn<Map<String, dynamic>>();
  final leagues = <String, List<Map<String, dynamic>>>{}.obs;
  final isLoadingLeagues = false.obs;
  final leaguesError = RxnString();
  
  final spotlight = <Map<String, dynamic>>[].obs;
  final leaderboard = <Map<String, dynamic>>[].obs;
  final currentSpotlightIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    loadAll();
  }

  Future<void> loadAll() async {
    await Future.wait([loadProfile(), loadLeagues(), loadWidgets()]);
  }

  Future<void> loadWidgets() async {
    if (_authService.token == null || _authService.token!.isEmpty) return;
    try {
      final data = await _authService.fetchDashboardWidgets();
      if (data['spotlight'] != null) {
        spotlight.assignAll(List<Map<String, dynamic>>.from(data['spotlight']));
      }
      if (data['leaderboard'] != null) {
        leaderboard.assignAll(List<Map<String, dynamic>>.from(data['leaderboard']));
      }
    } catch (e) {
      print('Failed to load widgets: $e');
    }
  }

  Future<void> loadProfile() async {
    if (_authService.token == null || _authService.token!.isEmpty) {
      error.value = 'You are not logged in';
      return;
    }

    isLoading.value = true;
    error.value = null;
    try {
      user.value = await _authService.fetchCurrentUser();
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadLeagues() async {
    if (_authService.token == null || _authService.token!.isEmpty) {
      leaguesError.value = 'You are not logged in';
      return;
    }

    isLoadingLeagues.value = true;
    leaguesError.value = null;

    try {
      final data = await _authService.fetchLeagues();
      // Safely convert the inner lists to List<Map<String, dynamic>>
      final typedData = data.map((key, value) => MapEntry(
            key,
            value.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
          ));
      leagues.assignAll(typedData);
    } catch (e) {
      leaguesError.value = e.toString();
    } finally {
      isLoadingLeagues.value = false;
    }
  }
}
