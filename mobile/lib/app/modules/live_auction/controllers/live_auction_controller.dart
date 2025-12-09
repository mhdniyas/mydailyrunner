import 'dart:async';
import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';

class LiveAuctionController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  late String leagueSlug;
  late String leagueName;
  
  final isLoading = true.obs;
  final currentState = Rxn<Map<String, dynamic>>();
  final recentBids = <Map<String, dynamic>>[].obs;
  final teamBalances = <Map<String, dynamic>>[].obs;
  
  Timer? _timer;

  final user = Rxn<Map<String, dynamic>>();
  final userTeamId = RxnInt();
  final isAuctioneer = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    leagueSlug = args['slug'];
    leagueName = args['name'];
    
    // Initial fetch
    _fetchUserAndRole();
    refreshData();
    
    // Polling every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      refreshData(silent: true);
    });
  }

  Future<void> _fetchUserAndRole() async {
    try {
      final userData = await _authService.fetchCurrentUser();
      user.value = userData;
      
      final myLeagues = await _authService.fetchMyLeagues();
      
      // Check if user is an auctioneer for this league
      isAuctioneer.value = false;
      if (myLeagues['auctioneer_leagues'] is List) {
        for (var l in myLeagues['auctioneer_leagues']) {
           if (l['slug'] == leagueSlug) {
             isAuctioneer.value = true;
             break;
           }
        }
      }
      
    } catch (e) {
      print('Error fetching user for auction: $e');
    }
  }

  Future<void> refreshData({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    try {
      final state = await _authService.fetchAuctionState(leagueSlug);
      currentState.value = state;
      
      final bids = await _authService.fetchRecentBids(leagueSlug);
      recentBids.assignAll(bids);
      
      final teams = await _authService.fetchTeamBalances(leagueSlug);
      teamBalances.assignAll(teams);
      
    } catch (e) {
      if (!silent) Get.snackbar('Error', 'Failed to refresh auction data');
      print(e);
    } finally {
      if (!silent) isLoading.value = false;
    }
  }

  int get nextBidAmount {
    final player = currentState.value?['current_player'];
    if (player == null) return 0;
    
    // Safely parse base_price
    int currentAmount = 0;
    if (player['base_price'] != null) {
      if (player['base_price'] is int) {
        currentAmount = player['base_price'];
      } else if (player['base_price'] is String) {
        currentAmount = int.tryParse(player['base_price']) ?? 0;
      } else if (player['base_price'] is double) {
        currentAmount = (player['base_price'] as double).toInt();
      }
    }
    
    final currentBidObj = currentState.value?['current_bid']; 
    if (currentBidObj != null && currentBidObj['amount'] != null) {
      // Safely parse current bid amount
      if (currentBidObj['amount'] is int) {
         currentAmount = currentBidObj['amount'];
      } else if (currentBidObj['amount'] is String) {
         currentAmount = int.tryParse(currentBidObj['amount']) ?? currentAmount;
      } else if (currentBidObj['amount'] is double) {
         currentAmount = (currentBidObj['amount'] as double).toInt();
      }
    }
    
    // Dynamic Increment Logic
    int increment = 50; // default
    if (currentAmount < 1000) {
      increment = 100;
    } else if (currentAmount < 5000) {
      increment = 200;
    } else {
      increment = 500;
    }
    
    return currentAmount + increment;
  }

  Future<void> placeBid() async {
    final player = currentState.value?['current_player'];
    if (player == null) return;
    
    final totalBid = nextBidAmount;
    
    try {
       await _authService.placeBid(player['id'], totalBid);
       Get.snackbar('Success', 'Bid placed successfully!', backgroundColor: Get.theme.primaryColor, colorText: Get.theme.colorScheme.onPrimary);
       refreshData(silent: true);
    } catch (e) {
      Get.snackbar('Bid Failed', e.toString(), backgroundColor: Get.theme.colorScheme.error, colorText: Get.theme.colorScheme.onError);
    }
  }

  final searchQuery = ''.obs;

  List<Map<String, dynamic>> get filteredTeams {
    if (searchQuery.isEmpty) return teamBalances;
    final query = searchQuery.value.toLowerCase();
    
    return teamBalances.where((team) {
      final teamName = (team['name'] ?? '').toString().toLowerCase();
      if (teamName.contains(query)) return true;
      
      final roster = team['roster'] as List? ?? [];
      final hasPlayer = roster.any((p) => (p['name'] ?? '').toString().toLowerCase().contains(query));
      return hasPlayer;
    }).toList();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
