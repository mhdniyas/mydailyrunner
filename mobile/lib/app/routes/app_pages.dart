import 'package:get/get.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/league_detail/bindings/league_detail_binding.dart';
import '../modules/league_detail/views/league_detail_view.dart';
import '../modules/welcome/bindings/welcome_binding.dart';
import '../modules/welcome/views/welcome_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/auctions_live/bindings/auctions_live_binding.dart';
import '../modules/auctions_live/views/auctions_live_view.dart';
import '../modules/live_auction/bindings/live_auction_binding.dart';
import '../modules/live_auction/views/live_auction_view.dart';
import '../modules/my_leagues/bindings/my_leagues_binding.dart';
import '../modules/my_leagues/views/my_leagues_view.dart';
import '../modules/my_teams/bindings/my_teams_binding.dart';
import '../modules/my_teams/views/my_teams_view.dart';



part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.WELCOME;

  static final routes = [
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.WELCOME,
      page: () => const WelcomeView(),
      binding: WelcomeBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: _Paths.LEAGUE_DETAIL,
      page: () => const LeagueDetailView(),
      binding: LeagueDetailBinding(),
    ),
    GetPage(
      name: _Paths.AUCTIONS_LIVE,
      page: () => const AuctionsLiveView(),
      binding: AuctionsLiveBinding(),
    ),
    GetPage(
      name: _Paths.LIVE_AUCTION_DETAIL,
      page: () => const LiveAuctionView(),
      binding: LiveAuctionBinding(),
    ),
    GetPage(
      name: _Paths.MY_LEAGUES,
      page: () => const MyLeaguesView(),
      binding: MyLeaguesBinding(),
    ),
    GetPage(
      name: _Paths.MY_TEAMS,
      page: () => const MyTeamsView(),
      binding: MyTeamsBinding(),
    ),
  ];
}
