import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/floating_bottom_nav.dart';
import '../controllers/home_controller.dart';
import '../../auth/controllers/auth_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF8F9FE), // Cleaner off-white background
      drawer: const _SideDrawer(),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(child: _TopNav(controller: controller)),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value != null) {
          return _ErrorState(
            message: controller.error.value!,
            onRetry: controller.loadProfile,
          );
        }

        final user = controller.user.value;
        final name = (user?['name'] ?? 'Player').toString();
        // final email = (user?['email'] ?? '').toString();

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome,',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1D1E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Upcoming Highlights',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1D1E),
              ),
            ),
            const SizedBox(height: 12),
            _UpcomingLeaguesBanner(controller: controller),
            const SizedBox(height: 24),

            // Sold Players Carousel
            Obx(() {
               if (controller.spotlight.isEmpty) return const SizedBox.shrink();
               return Column(
                 crossAxisAlignment: CrossAxisAlignment.stretch,
                 children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'GLOBAL SPOTLIGHT',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1565C0),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      child: Text(
                        'Sold Players',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A1D1E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 220,
                      child: PageView.builder(
                        controller: PageController(viewportFraction: 0.9),
                        onPageChanged: (index) => controller.currentSpotlightIndex.value = index,
                        itemCount: controller.spotlight.length,
                        itemBuilder: (context, index) {
                          final player = controller.spotlight[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Card(
                              elevation: 4,
                              shadowColor: Colors.black12,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Container(
                                 padding: const EdgeInsets.all(16),
                                 decoration: BoxDecoration(
                                   color: Colors.white,
                                   borderRadius: BorderRadius.circular(16),
                                 ),
                                 child: Row(
                                   children: [
                                     CircleAvatar(
                                       radius: 40,
                                        backgroundColor: Colors.grey[100],
                                       backgroundImage: player['photo'] != null ? NetworkImage(player['photo']) : null,
                                       child: player['photo'] == null ? Text((player['name'] ?? '?')[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)) : null,
                                     ),
                                     const SizedBox(width: 16),
                                     Expanded(
                                       child: Column(
                                         mainAxisAlignment: MainAxisAlignment.center,
                                         crossAxisAlignment: CrossAxisAlignment.start,
                                         children: [
                                           Text(
                                             player['name'] ?? 'Unknown',
                                             maxLines: 1,
                                             overflow: TextOverflow.ellipsis,
                                             style: GoogleFonts.inter(
                                               fontSize: 18,
                                               fontWeight: FontWeight.bold,
                                               color: const Color(0xFF1A1D1E),
                                             ),
                                           ),
                                           const SizedBox(height: 4),
                                            Text(
                                             player['league_name'] ?? '',
                                             maxLines: 1,
                                             overflow: TextOverflow.ellipsis,
                                             style: GoogleFonts.inter(
                                               fontSize: 12,
                                               color: Colors.grey[600],
                                             ),
                                           ),
                                           const SizedBox(height: 12),
                                           Container(
                                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                             decoration: BoxDecoration(
                                               color: Colors.green[50],
                                               borderRadius: BorderRadius.circular(20),
                                             ),
                                             child: Text(
                                               'SOLD FOR ₹${(player['price'] ?? 0)}',
                                               style: GoogleFonts.inter(
                                                 fontSize: 12,
                                                 fontWeight: FontWeight.bold,
                                                 color: Colors.green[700],
                                               ),
                                             ),
                                           ),
                                         ],
                                       ),
                                     ),
                                   ],
                                 ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Pagination Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        controller.spotlight.length > 5 ? 5 : controller.spotlight.length, 
                        (index) => Obx(() {
                           final isActive = controller.currentSpotlightIndex.value == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: isActive ? 24 : 8,
                            decoration: BoxDecoration(
                              color: isActive ? const Color(0xFF1565C0) : Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 32),
                 ],
               );
            }),

            // Auction Leaderboard
            Obx(() {
               if (controller.leaderboard.isEmpty) return const SizedBox.shrink();
               return Column(
                 crossAxisAlignment: CrossAxisAlignment.stretch,
                 children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Text(
                            'Auction',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A1D1E),
                            ),
                          ),
                           Text(
                            ' Leaderboard',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1565C0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      child: Text(
                        'Top valued players across all leagues',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: controller.leaderboard.take(3).map((player) {
                          final index = controller.leaderboard.indexOf(player);
                          final rank = index + 1;
                          final isTop = rank == 1;
                          
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                children: [
                                    if (isTop) ...[
                                       Icon(Icons.emoji_events_rounded, color: const Color(0xFFFFD700), size: 24),
                                       const SizedBox(height: 4),
                                    ],
                                   Stack(
                                     alignment: Alignment.bottomRight,
                                     children: [
                                       Container(
                                         decoration: BoxDecoration(
                                           shape: BoxShape.circle,
                                           border: Border.all(
                                             color: isTop ? const Color(0xFFFFD700) : Colors.transparent,
                                             width: 3,
                                           ),
                                         ),
                                         child: CircleAvatar(
                                           radius: isTop ? 35 : 28,
                                            backgroundColor: Colors.grey[100],
                                           backgroundImage: player['photo'] != null ? NetworkImage(player['photo']) : null,
                                           child: player['photo'] == null ? Text((player['name'] ?? '?')[0], style: const TextStyle(fontWeight: FontWeight.bold)) : null,
                                         ),
                                       ),
                                       Container(
                                         width: 20,
                                         height: 20,
                                         alignment: Alignment.center,
                                         decoration: BoxDecoration(
                                           color: isTop ? const Color(0xFFFFD700) : Colors.grey[300],
                                           shape: BoxShape.circle,
                                           border: Border.all(color: Colors.white, width: 2),
                                         ),
                                         child: Text(
                                           '$rank',
                                           style: GoogleFonts.inter(
                                             fontSize: 10,
                                             fontWeight: FontWeight.bold,
                                             color: isTop ? Colors.white : Colors.black54,
                                           ),
                                         ),
                                       ),
                                     ],
                                   ),
                                   const SizedBox(height: 8),
                                    Text(
                                     player['name'] ?? 'Unknown',
                                     maxLines: 1,
                                     overflow: TextOverflow.ellipsis,
                                     textAlign: TextAlign.center,
                                     style: GoogleFonts.inter(
                                       fontSize: 12,
                                       fontWeight: FontWeight.bold,
                                       color: const Color(0xFF1A1D1E),
                                     ),
                                   ),
                                   const SizedBox(height: 4),
                                   Text(
                                     '₹${(player['price'] ?? 0)/1000}K',
                                     style: GoogleFonts.inter(
                                       fontSize: 12,
                                       fontWeight: FontWeight.bold,
                                       color: Colors.green[700],
                                     ),
                                   ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 32),
                 ],
               );
            }),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Leagues',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1D1E),
                  ),
                ),
                IconButton(
                  onPressed: controller.loadLeagues,
                  icon: const Icon(Icons.refresh, size: 20),
                  color: Colors.grey[600],
                  tooltip: 'Refresh',
                )
              ],
            ),
            const SizedBox(height: 8),
            _LeaguesSection(controller: controller),
            const SizedBox(height: 80), // Bottom padding for FAB/Nav
          ],
        );
      }),
      bottomNavigationBar: const FloatingBottomNav(currentIndex: 0),
    );
  }

  void _comingSoon() {
    Get.snackbar(
      'Coming soon',
      'This feature is under development.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF333333),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}

class _SideDrawer extends StatelessWidget {
  const _SideDrawer();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final authController = Get.find<AuthController>();
    final user = controller.user.value;
    final name = (user?['name'] ?? 'Player').toString();
    final photo = user?['photo'] as String?;

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4c40f7), Color(0xFF7e59f5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    image: photo != null ? DecorationImage(image: NetworkImage(photo), fit: BoxFit.cover) : null,
                  ),
                  child: photo == null ? Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4c40f7),
                      ),
                    ),
                  ) : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Welcome,',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _DrawerItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  onTap: () {
                    Get.back();
                    if (Get.currentRoute != Routes.HOME) Get.offAllNamed(Routes.HOME);
                  },
                ),
                _DrawerItem(
                  icon: Icons.emoji_events_rounded,
                  label: 'My Leagues',
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.MY_LEAGUES);
                  },
                ),
                _DrawerItem(
                  icon: Icons.groups_2_rounded,
                  label: 'My Teams',
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.MY_TEAMS);
                  },
                ),
                _DrawerItem(
                  icon: Icons.gavel_rounded,
                  label: 'Auctions',
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.AUCTIONS_LIVE);
                  },
                ),
                const Divider(height: 32),
                _DrawerItem(
                  icon: Icons.person_outline_rounded,
                  label: 'My Profile',
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.PROFILE);
                  },
                ),
                _DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () {
                     Get.back();
                     Get.snackbar('Coming Soon', 'Settings are under development');
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _DrawerItem(
              icon: Icons.logout_rounded,
              label: 'Logout',
              color: Colors.red[700],
              onTap: () {
                Get.back();
                authController.logout();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24, top: 8),
            child: Text(
              'Version 1.0.0',
              style: GoogleFonts.inter(
                color: Colors.grey[400],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? const Color(0xFF2B3A48)),
      title: Text(
        label,
        style: GoogleFonts.inter(
          color: color ?? const Color(0xFF1A1D1E),
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      horizontalTitleGap: 12,
    );
  }
}

class _TopNav extends StatelessWidget {
  final HomeController controller;

  const _TopNav({required this.controller});

  @override
  Widget build(BuildContext context) {
    // final userName =
    //     (controller.user.value?['name'] ?? 'Player').toString().trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF2B3A48), // Dark sleek logo bg
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.sports_soccer,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'MakeMyLeague',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1D1E),
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          InkWell(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.menu_rounded, color: Color(0xFF1A1D1E)),
            ),
          ),
        ],
      ),
    );
  }
}



class _UpcomingLeaguesBanner extends StatelessWidget {
  final HomeController controller;

  const _UpcomingLeaguesBanner({required this.controller});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Flatten for the upcoming banner
      final allLeagues = controller.leagues.values.expand((l) => l).toList();
      
      final leagues = allLeagues
          .map((league) {
            final start = DateTime.tryParse(
              (league['start_date'] ?? '').toString(),
            );
            return {
              'name': (league['name'] ?? '').toString(),
              'game': league['game']?['name']?.toString() ?? 'Game',
              'start': start,
              'status': (league['status'] ?? '').toString(),
              'context': (league['context'] ?? '').toString(),
              'logo': league['logo'] as String?,
            };
          })
          .where((l) {
            final date = l['start'] as DateTime?;
            if (date == null) return false;
            return date.isAfter(DateTime.now().subtract(const Duration(days: 1)));
          })
          .toList()
        ..sort((a, b) =>
            (a['start'] as DateTime).compareTo(b['start'] as DateTime));

      final topThree = leagues.take(3).toList();

      if (topThree.isEmpty) {
        return _EmptyBanner(onRetry: controller.loadLeagues);
      }

      return SizedBox(
        height: 154,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: topThree.length,
          clipBehavior: Clip.none,
          itemBuilder: (context, index) {
            final item = topThree[index];
            final date = item['start'] as DateTime?;
            final dateLabel = date != null
                ? '${date.day}/${date.month}/${date.year}'
                : 'TBA';
            final status = (item['status'] as String? ?? '').toUpperCase();
            final logo = item['logo'] as String?;

            return Container(
              width: MediaQuery.of(context).size.width * 0.8,
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2B3A48),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2B3A48).withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (item['context'] as String? ?? '').toUpperCase(),
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _statusColor(status),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              status,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      if (logo != null && logo.isNotEmpty)
                        Container(
                          width: 42,
                          height: 42,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                              image: NetworkImage(logo),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item['game']} • $dateLabel',
                              style: GoogleFonts.inter(
                                color: Colors.white.withOpacity(0.6),
                                fontWeight: FontWeight.w400,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }
}

class _EmptyBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy_rounded, size: 32, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            'No upcoming leagues',
            style: GoogleFonts.inter(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}

class _LeaguesSection extends StatelessWidget {
  final HomeController controller;

  const _LeaguesSection({required this.controller});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF2E7D32); // Green
      case 'pending':
        return const Color(0xFFE65100); // Orange
      case 'completed':
        return const Color(0xFF1565C0); // Blue
      case 'cancelled':
        return const Color(0xFFC62828); // Red
      default:
        return const Color(0xFF455A64);
    }
  }

  String _contextLabel(String context) {
    switch (context) {
      case 'organized':
        return 'Organizer';
      case 'playing':
        return 'Player';
      case 'team_owner':
        return 'Team Owner';
      case 'auctioneer':
        return 'Auctioneer';
      case 'requested':
        return 'Requested';
      default:
        return context;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingLeagues.value) {
        return const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.leaguesError.value != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  controller.leaguesError.value!,
                  style: TextStyle(color: Colors.red[700]),
                ),
                TextButton(
                  onPressed: controller.loadLeagues,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        );
      }

      final leaguesMap = controller.leagues;

      if (leaguesMap.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              'No leagues found.',
              style: GoogleFonts.inter(color: Colors.grey[500]),
            ),
          ),
        );
      }

      // Order of display
      const orderedKeys = [
        'organized',
        'playing',
        'requested',
        'team_owner',
        'auctioneer'
      ];

      return Column(
        children: orderedKeys.map((key) {
          final list = leaguesMap[key];
          if (list == null || list.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 4),
                child: Text(
                  _contextLabel(key),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1D1E),
                  ),
                ),
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final league = list[index];
                  return GestureDetector(
                    onTap: () =>
                        Get.toNamed(Routes.LEAGUE_DETAIL, arguments: league),
                    child: _LeagueCard(
                      name: (league['name'] ?? '').toString(),
                      season: league['season']?.toString() ?? '',
                      game: league['game']?['name']?.toString() ?? 'Game',
                      status: (league['status'] ?? '').toString(),
                      startDate: (league['start_date'] ?? '').toString(),
                      endDate: (league['end_date'] ?? '').toString(),
                      teamsCount: int.tryParse('${league['teams_count']}') ?? 0,
                      playersCount:
                          int.tryParse('${league['players_count']}') ?? 0,
                      contextLabel: _contextLabel(
                          (league['context'] ?? '').toString()),
                      statusColor:
                          _statusColor((league['status'] ?? '').toString()),
                      winnerTeam: league['winner_team']?['name']?.toString(),
                      runnerTeam: league['runner_team']?['name']?.toString(),
                      logo: (league['logo'] ?? '').toString(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          );
        }).toList(),
      );
    });
  }
}

class _LeagueCard extends StatelessWidget {
  final String name;
  final String season;
  final String game;
  final String status;
  final String startDate;
  final String endDate;
  final int teamsCount;
  final int playersCount;
  final String contextLabel;
  final Color statusColor;
  final String? winnerTeam;
  final String? runnerTeam;
  final String? logo;

  const _LeagueCard({
    required this.name,
    required this.season,
    required this.game,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.teamsCount,
    required this.playersCount,
    required this.contextLabel,
    required this.statusColor,
    this.winnerTeam,
    this.runnerTeam,
    this.logo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F4F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60, // Increased size check
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    image: (logo != null && logo!.isNotEmpty)
                        ? DecorationImage(
                            image: NetworkImage(logo!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: (logo == null || logo!.isEmpty)
                      ? Icon(Icons.sports_soccer, color: Colors.grey[300])
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1A1D1E),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$game • Season $season',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey[100]),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 14, color: Colors.grey[400]),
                    const SizedBox(width: 6),
                    Text(
                      '$startDate - $endDate',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Replaced Row with LayoutBuilder + Wrap or just Wrap
                // Wrap is safer for variable widths
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatChip(
                      icon: Icons.groups_outlined,
                      label: '$teamsCount Teams',
                    ),
                    _StatChip(
                      icon: Icons.person_outline,
                      label: '$playersCount Players',
                    ),
                    if (winnerTeam != null)
                      _StatChip(
                        icon: Icons.emoji_events_outlined,
                        label: 'Winner: $winnerTeam',
                        color: const Color(0xFFF9A825), // Gold-ish
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (contextLabel.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FE),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Text(
                'Role: $contextLabel',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _StatChip({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? Colors.blue).withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? Colors.blue[700]),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? Colors.blue[700],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Colors.deepOrange),
            const SizedBox(height: 16),
            Text(
              'Oops!',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1D1E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2B3A48),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(120, 48)),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
