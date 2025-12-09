import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/models/team_model.dart';
import '../../../data/models/league_player_model.dart';
import '../../../data/services/auth_service.dart';

class LeagueDetailController extends GetxController with GetSingleTickerProviderStateMixin {
  final AuthService _authService = Get.find<AuthService>();
  
  late final Map<String, dynamic> league;
  late TabController tabController;

  // Teams Data
  final teams = <LeagueTeam>[].obs;
  final isLoadingTeams = false.obs;
  final teamsError = RxnString();

  // Players Data
  final players = <LeaguePlayer>[].obs;
  final playerCounts = Rxn<LeaguePlayerCounts>();
  final isLoadingPlayers = false.obs;
  final playersError = RxnString();
  final playerSearch = ''.obs;
  final playerFilterStatus = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    league = Get.arguments as Map<String, dynamic>;
    tabController = TabController(length: 3, vsync: this);
    
    // Load initial data
    loadTeams();
    loadPlayers();
    
    // Debounce search
    debounce(playerSearch, (_) => loadPlayers(), time: const Duration(milliseconds: 500));
  }
  
  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  Future<void> loadTeams() async {
    isLoadingTeams.value = true;
    teamsError.value = null;
    try {
      final slug = league['slug'] as String;
      final data = await _authService.fetchLeagueTeams(slug);
      teams.assignAll(data);
    } catch (e) {
      teamsError.value = e.toString();
    } finally {
      isLoadingTeams.value = false;
    }
  }

  Future<void> loadPlayers() async {
    isLoadingPlayers.value = true;
    playersError.value = null;
    try {
      final slug = league['slug'] as String;
      final response = await _authService.fetchLeaguePlayers(
        slug, 
        status: playerFilterStatus.value,
        search: playerSearch.value,
      );
      players.assignAll(response.players);
      playerCounts.value = response.counts;
    } catch (e) {
      playersError.value = e.toString();
    } finally {
      isLoadingPlayers.value = false;
    }
  }

  void updatePlayerFilter(String status) {
    if (playerFilterStatus.value == status) return;
    playerFilterStatus.value = status;
    loadPlayers();
  }
}
