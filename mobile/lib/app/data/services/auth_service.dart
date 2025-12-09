import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/team_model.dart';
import '../models/league_player_model.dart';

class AuthService extends GetxService {
  /// Override with `--dart-define=API_BASE_URL=http://<host>/api`
  /// when targeting emulators or different environments.
  static const String baseUrl = 'https://makemyleague.app/api';
  static const String imageBaseUrl = 'https://makemyleague.app';

  String? _token;

  String? get token => _token;

  void logout() {
    _token = null;
  }

  Future<Map<String, dynamic>> login(String mobile, String pin) async {
    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/login'),
      headers: {'Accept': 'application/json'},
      body: {
        'mobile': mobile,
        'pin': pin,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      _token = data['token'] as String?;
      if (_token == null || _token!.isEmpty) {
        throw 'Missing token in response';
      }
      return data;
    } else {
      final error = json.decode(response.body) as Map<String, dynamic>;
      throw error['message'] ?? 'Login failed';
    }
  }

  Future<Map<String, dynamic>> register(String name, String mobile, String pin) async {
    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/register'),
      headers: {'Accept': 'application/json'},
      body: {
        'name': name,
        'mobile': mobile,
        'pin': pin,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      _token = data['token'] as String?;
      if (_token == null || _token!.isEmpty) {
        throw 'Missing token in response';
      }
      return data;
    } else {
      final error = json.decode(response.body) as Map<String, dynamic>;
      throw error['message'] ?? 'Registration failed';
    }
  }

  Future<Map<String, dynamic>> fetchCurrentUser() async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/user'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }

    // Try to surface API error detail if present
    try {
      final error = json.decode(response.body) as Map<String, dynamic>;
      throw error['message'] ?? 'Failed to fetch user profile';
    } catch (_) {
      throw 'Failed to fetch user profile';
    }
  }

  Future<Map<String, List<dynamic>>> fetchLeagues() async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/leagues'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final Map<String, List<dynamic>> leagues = {};

      data.forEach((category, items) {
        if (items is List) {
          final List<dynamic> categoryItems = [];
          for (final item in items) {
            if (item is Map) {
              // Normalize logo URL
              if (item['logo'] != null) {
                item['logo'] = _normalizeUrl(item['logo'].toString());
              }
              categoryItems.add({...item, 'context': category});
            }
          }
          if (categoryItems.isNotEmpty) {
            leagues[category] = categoryItems;
          }
        }
      });
      return leagues;
    } else {
      throw 'Failed to load leagues';
    }
  }

  Future<Map<String, dynamic>> fetchDashboardWidgets() async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/dashboard/widgets'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      
      // Normalize image URLs in the response
      if (data['spotlight'] is List) {
        for (var item in data['spotlight']) {
           if (item is Map && item['photo'] != null) {
             item['photo'] = _normalizeUrl(item['photo'].toString());
           }
        }
      }
      
      if (data['leaderboard'] is List) {
        for (var item in data['leaderboard']) {
           if (item is Map && item['photo'] != null) {
             item['photo'] = _normalizeUrl(item['photo'].toString());
           }
        }
      }
      
      return data;
    } else {
      throw 'Failed to load dashboard widgets';
    }
  }
  Future<List<LeagueTeam>> fetchLeagueTeams(String slug) async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/leagues/$slug/teams'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List data = json['data'];
      // Note: LeagueTeam.fromJson might need update if it parses logo internally, 
      // but usually better to parse raw JSON map first if possible.
      // Since LeagueTeam is a model, we can't easily inject the helper here without parsing manualy.
      // However, for now we assume models handle `fromJson`. 
      // Ideally we should sanitize data list before mapping.
      for(var item in data) {
         if(item is Map && item['logo'] != null) {
            item['logo'] = _normalizeUrl(item['logo'].toString());
         }
      }
      return data.map((e) => LeagueTeam.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load teams');
    }
  }

  Future<LeaguePlayerResponse> fetchLeaguePlayers(String slug, {String status = 'all', String search = ''}) async {
    final uri = Uri.parse('${AuthService.baseUrl}/leagues/$slug/players').replace(queryParameters: {
      'status': status,
      if (search.isNotEmpty) 'search': search,
    });

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      return LeaguePlayerResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load players');
    }
  }
  Future<List<Map<String, dynamic>>> fetchLiveAuctions() async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/live-auctions'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['leagues'] is List) {
         final leagues = List<Map<String, dynamic>>.from(json['leagues']);
         for (var league in leagues) {
           if (league['logo'] != null) {
             league['logo'] = _normalizeUrl(league['logo'].toString());
           }
         }
         return leagues;
      }
      return [];
    } else {
      throw 'Failed to load live auctions';
    }
  }

  Future<Map<String, dynamic>> fetchAuctionState(String leagueSlug) async {
     if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/auctions/league/$leagueSlug/current-state'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

     if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true) {
         // Normalize current player photo
         if (json['current_player'] is Map && json['current_player']['photo'] != null) {
            json['current_player']['photo'] = _normalizeUrl(json['current_player']['photo'].toString());
         }
         return json;
      }
      throw 'Failed to fetch auction state';
    } else {
      throw 'Failed to load auction state';
    } 
  }

  Future<List<Map<String, dynamic>>> fetchRecentBids(String leagueSlug) async {
      if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/auctions/league/$leagueSlug/recent-bids'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['bids'] is List) {
         final bids = List<Map<String, dynamic>>.from(json['bids']);
         // Add normalization if photo is used later
         return bids;
      }
      return [];
    } else {
      throw 'Failed to load recent bids';
    }
  }

    Future<List<Map<String, dynamic>>> fetchTeamBalances(String leagueSlug) async {
      if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/auctions/league/$leagueSlug/team-balances'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['teams'] is List) {
         final teams = List<Map<String, dynamic>>.from(json['teams']);
         for(var team in teams) {
            // Normalize Team Logo
            if(team is Map && team['logo'] != null) {
               team['logo'] = _normalizeUrl(team['logo'].toString());
            }
            
            // Normalize Roster Photos
            if(team is Map && team['roster'] != null && team['roster'] is List) {
               for(var player in team['roster']) {
                  if(player is Map && player['photo'] != null) {
                      player['photo'] = _normalizeUrl(player['photo'].toString());
                  }
               }
            }
         }
         return teams;
      }
      return [];
    } else {
      throw 'Failed to load team balances';
    }
  }
  Future<Map<String, dynamic>> fetchMyLeagues() async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/my-leagues'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      
      // Explicitly normalize each list to avoid any reference issues
      ['organized_leagues', 'playing_leagues', 'requested_leagues', 'team_owner_leagues', 'auctioneer_leagues'].forEach((key) {
        if (data[key] is List) {
           for (var item in data[key]) {
             if (item is Map) {
                if (item['logo'] != null) item['logo'] = _normalizeUrl(item['logo'].toString());
                
                // Nested context info normalization if needed
                if (item['game'] is Map && item['game']['icon'] != null) {
                   item['game']['icon'] = _normalizeUrl(item['game']['icon'].toString());
                }
             }
           }
        }
      });

      return data;
    } else {
      throw 'Failed to load my leagues';
    }
  }

  Future<Map<String, dynamic>> fetchMyTeams() async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/my-teams'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      
      // Explicitly normalize lists
      ['owned_teams', 'player_teams', 'requested_teams'].forEach((key) {
         if (data[key] is List) {
            for (var item in data[key]) {
               if (item is Map) {
                  // Direct logo
                  if (item['logo'] != null) item['logo'] = _normalizeUrl(item['logo'].toString());

                  // Nested LeagueTeam
                  if (item['league_team'] is Map) {
                     var lt = item['league_team'];
                     if (lt['team'] is Map && lt['team']['logo'] != null) {
                        lt['team']['logo'] = _normalizeUrl(lt['team']['logo'].toString());
                     }
                     if (lt['league'] is Map && lt['league']['logo'] != null) {
                        lt['league']['logo'] = _normalizeUrl(lt['league']['logo'].toString());
                     }
                  }
               }
            }
         }
      });
      
      return data;
    } else {
      throw 'Failed to load my teams';
    }
  }

  void _normalizeListImages(dynamic list) {
    if (list is List) {
      for (var item in list) {
        if (item is Map) {
          // Normalize direct logo
          if (item['logo'] != null) {
             item['logo'] = _normalizeUrl(item['logo'].toString());
          }
          
          // Normalize nested league/team logos if present (common in MyTeams response)
          if (item['league_team'] is Map && item['league_team']['team'] is Map) {
             if (item['league_team']['team']['logo'] != null) {
                item['league_team']['team']['logo'] = _normalizeUrl(item['league_team']['team']['logo'].toString());
             }
          }
           if (item['league_team'] is Map && item['league_team']['league'] is Map) {
             if (item['league_team']['league']['logo'] != null) {
                item['league_team']['league']['logo'] = _normalizeUrl(item['league_team']['league']['logo'].toString());
             }
          }
        }
      }
    }
  }

  String _normalizeUrl(String url) {
    if (url.isEmpty) return url;
        
    // Fix bad absolute URLs that are missing 'storage'
    // Example: https://makemyleague.app/leagues/logos/x.jpg -> .../storage/leagues/logos/x.jpg
    if (url.startsWith('http://') || url.startsWith('https://')) {
      if (url.contains(AuthService.imageBaseUrl)) {
        // If it points to our domain but is missing 'storage' for known upload paths
        if (!url.contains('/storage/') && 
            (url.contains('/leagues/') || url.contains('/teams/') || url.contains('/players/'))) {
             return url.replaceFirst(AuthService.imageBaseUrl, '${AuthService.imageBaseUrl}/storage');
        }
      }
      return url;
    }
    
    var path = url;
    if (path.startsWith('file://')) {
      path = path.replaceFirst('file://', '');
    }
    
    // Remove leading slash for consistent handling
    if (path.startsWith('/')) {
      path = path.substring(1);
    }
    
    // If path points to known public directories, use as is
    if (path.startsWith('storage/') || 
        path.startsWith('images/') || 
        path.startsWith('assets/')) {
      return '${AuthService.imageBaseUrl}/$path';
    }
    
    // Default assumption: specific upload folders need 'storage/' prefix
    // Only apply if it looks like a relative path (not starting with typical API routes)
    return '${AuthService.imageBaseUrl}/storage/$path';
  }
  Future<Map<String, dynamic>> updateProfileImage(String imagePath) async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    var request = http.MultipartRequest('POST', Uri.parse('${AuthService.baseUrl}/profile'));
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $_token',
      'X-Requested-With': 'XMLHttpRequest',
    });

    request.files.add(await http.MultipartFile.fromPath('photo', imagePath));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
       try {
        final error = json.decode(response.body) as Map<String, dynamic>;
        throw error['message'] ?? 'Failed to update profile image';
      } catch (_) {
        throw 'Failed to update profile image: ${response.statusCode}';
      }
    }
  }

  Future<Map<String, dynamic>> placeBid(int leaguePlayerId, int amount, {int? leagueTeamId}) async {
    if (_token == null || _token!.isEmpty) {
      throw 'User not authenticated';
    }

    final body = {
      'league_player_id': leaguePlayerId,
      'base_price': amount, 
      'increment': 0, 
      if (leagueTeamId != null) 'league_team_id': leagueTeamId,
    };

    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/auction/call'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
        'X-Requested-With': 'XMLHttpRequest',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
       try {
        final error = json.decode(response.body) as Map<String, dynamic>;
        throw error['message'] ?? 'Failed to place bid';
      } catch (_) {
        throw 'Failed to place bid: ${response.statusCode}';
      }
    }
  }
}
