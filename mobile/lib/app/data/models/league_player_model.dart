import '../services/auth_service.dart';

class LeaguePlayer {
  final int id;
  final String slug;
  final String name;
  final String? photo;
  final String position;
  final String localBody;
  final String status;
  final num price;
  final bool isRetained;

  LeaguePlayer({
    required this.id,
    required this.slug,
    required this.name,
    this.photo,
    required this.position,
    required this.localBody,
    required this.status,
    required this.price,
    required this.isRetained,
  });

  factory LeaguePlayer.fromJson(Map<String, dynamic> json) {
    return LeaguePlayer(
      id: json['id'],
      slug: json['slug'],
      name: json['name'] ?? 'Unknown',
      photo: _imageUrl(json['photo']),
      position: json['position'] ?? 'Role',
      localBody: json['local_body'] ?? 'Unknown',
      status: json['status'] ?? 'pending',
      price: json['price'] ?? 0,
      isRetained: json['is_retained'] ?? false,
    );
  }

  static String? _imageUrl(String? path) {
    if (path == null) return null;
    if (path.startsWith('http')) return path;
    if (path.startsWith('/')) return '${AuthService.imageBaseUrl}$path';
    return path;
  }
}

class LeaguePlayerCounts {
  final int total;
  final int retained;
  final int sold;
  final int available;
  final int unsold;

  LeaguePlayerCounts({
    required this.total,
    required this.retained,
    required this.sold,
    required this.available,
    required this.unsold,
  });

  factory LeaguePlayerCounts.fromJson(Map<String, dynamic> json) {
    return LeaguePlayerCounts(
      total: json['total'] ?? 0,
      retained: json['retained'] ?? 0,
      sold: json['sold'] ?? 0,
      available: json['available'] ?? 0,
      unsold: json['unsold'] ?? 0,
    );
  }
}

class LeaguePlayerResponse {
  final LeaguePlayerCounts counts;
  final List<LeaguePlayer> players;

  LeaguePlayerResponse({
    required this.counts,
    required this.players,
  });

  factory LeaguePlayerResponse.fromJson(Map<String, dynamic> json) {
    return LeaguePlayerResponse(
      counts: LeaguePlayerCounts.fromJson(json['counts'] ?? {}),
      players: (json['data'] as List? ?? [])
          .map((e) => LeaguePlayer.fromJson(e))
          .toList(),
    );
  }
}
