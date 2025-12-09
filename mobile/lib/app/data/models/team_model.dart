import '../services/auth_service.dart';

class LeagueTeam {
  final int id;
  final String slug;
  final String status;
  final int playersCount;
  final Team team;
  final Wallet wallet;
  final List<SquadPlayer> squad;

  LeagueTeam({
    required this.id,
    required this.slug,
    required this.status,
    required this.playersCount,
    required this.team,
    required this.wallet,
    required this.squad,
  });

  factory LeagueTeam.fromJson(Map<String, dynamic> json) {
    return LeagueTeam(
      id: json['id'],
      slug: json['slug'],
      status: json['status'],
      playersCount: json['players_count'] ?? 0,
      team: Team.fromJson(json['team'] ?? {}),
      wallet: Wallet.fromJson(json['wallet'] ?? {}),
      squad: (json['squad'] as List? ?? [])
          .map((e) => SquadPlayer.fromJson(e))
          .toList(),
    );
  }
}

class Team {
  final int id;
  final String name;
  final String slug;
  final String? logo;
  final String? banner;
  final String ownerName;

  Team({
    required this.id,
    required this.name,
    required this.slug,
    this.logo,
    this.banner,
    required this.ownerName,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      logo: _imageUrl(json['logo']),
      banner: _imageUrl(json['banner']),
      ownerName: json['owner_name'] ?? '',
    );
  }

  static String? _imageUrl(String? path) {
    if (path == null) return null;
    if (path.startsWith('http')) return path;
    if (path.startsWith('/')) return '${AuthService.imageBaseUrl}$path';
    return path;
  }
}

class Wallet {
  final num remaining;
  final num spent;
  final int retainedCount;

  Wallet({
    required this.remaining,
    required this.spent,
    required this.retainedCount,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      remaining: json['remaining'] ?? 0,
      spent: json['spent'] ?? 0,
      retainedCount: json['retained_count'] ?? 0,
    );
  }
}

class SquadPlayer {
  final int id;
  final String name;
  final String? photo;
  final num price;
  final bool isRetained;
  final String? position;

  SquadPlayer({
    required this.id,
    required this.name,
    this.photo,
    required this.price,
    required this.isRetained,
    this.position,
  });

  factory SquadPlayer.fromJson(Map<String, dynamic> json) {
    return SquadPlayer(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      photo: Team._imageUrl(json['photo']),
      price: json['price'] ?? 0,
      isRetained: json['is_retained'] ?? false,
      position: json['position'],
    );
  }
}
