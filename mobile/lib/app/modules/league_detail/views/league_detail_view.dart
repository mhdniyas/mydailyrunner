import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/league_detail_controller.dart';

class LeagueDetailView extends GetView<LeagueDetailController> {
  const LeagueDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          controller.league['name'] ?? 'League Details',
          style: GoogleFonts.inter(
            color: const Color(0xFF1A1D1E),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1A1D1E), size: 20),
          onPressed: () => Get.back(),
        ),
        bottom: TabBar(
          controller: controller.tabController,
          labelColor: const Color(0xFF2B3A48),
          unselectedLabelColor: Colors.grey[400],
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
          indicatorColor: const Color(0xFF2B3A48),
          tabs: const [
            Tab(text: 'Teams'),
            Tab(text: 'Players'),
            Tab(text: 'Info'),
          ],
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: const [
          _TeamsTab(),
          _PlayersTab(),
          _InfoTab(), // Placeholder
        ],
      ),
    );
  }
}

class _TeamsTab extends GetView<LeagueDetailController> {
  const _TeamsTab();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingTeams.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.teamsError.value != null) {
        return Center(child: Text('Error: ${controller.teamsError.value}'));
      }
      if (controller.teams.isEmpty) {
        return const Center(child: Text('No teams found'));
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.teams.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final leagueTeam = controller.teams[index];
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    image: leagueTeam.team.banner != null
                        ? DecorationImage(
                            image: NetworkImage(leagueTeam.team.banner!),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: leagueTeam.team.banner == null ? Colors.blue[600] : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            transform: Matrix4.translationValues(0, -30, 0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                ),
                              ],
                              image: leagueTeam.team.logo != null
                                  ? DecorationImage(
                                      image: NetworkImage(leagueTeam.team.logo!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: leagueTeam.team.logo == null
                                ? Center(
                                    child: Text(
                                      leagueTeam.team.name[0],
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  leagueTeam.team.name,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  leagueTeam.team.ownerName,
                                  style: GoogleFonts.inter(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${leagueTeam.playersCount}',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Colors.blue[700],
                                ),
                              ),
                              Text(
                                'Players',
                                style: GoogleFonts.inter(
                                  color: Colors.grey[500],
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Squad Grid
                      if (leagueTeam.squad.isNotEmpty) ...[
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text('SQUAD', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[500])),
                             Text('${leagueTeam.squad.length} players', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400])),
                           ],
                         ),
                         const SizedBox(height: 8),
                         GridView.builder(
                           shrinkWrap: true,
                           physics: const NeverScrollableScrollPhysics(),
                           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                             crossAxisCount: 4,
                             childAspectRatio: 0.7,
                             mainAxisSpacing: 8,
                             crossAxisSpacing: 8,
                           ),
                           itemCount: leagueTeam.squad.length,
                           itemBuilder: (context, idx) {
                             final player = leagueTeam.squad[idx];
                             return Column(
                               children: [
                                 Stack(
                                   children: [
                                     Container(
                                       width: 40,
                                       height: 40,
                                       decoration: BoxDecoration(
                                         color: Colors.grey[100],
                                         shape: BoxShape.circle,
                                         border: Border.all(
                                           color: player.isRetained ? Colors.amber : Colors.transparent,
                                           width: 2,
                                         ),
                                         image: player.photo != null
                                             ? DecorationImage(
                                                 image: NetworkImage(player.photo!),
                                                 fit: BoxFit.cover,
                                               )
                                             : null,
                                       ),
                                       child: player.photo == null
                                           ? Center(child: Text(player.name[0], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)))
                                           : null,
                                     ),
                                     if (player.isRetained)
                                       const Positioned(
                                         top: 0,
                                         right: 0,
                                         child: Icon(Icons.star, size: 12, color: Colors.amber),
                                       ),
                                   ],
                                 ),
                                 const SizedBox(height: 4),
                                 Text(
                                   player.name.split(' ').first,
                                   maxLines: 1,
                                   overflow: TextOverflow.ellipsis,
                                   style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                                 ),
                                 Text(
                                   player.isRetained ? 'Retained' : '₹${player.price}',
                                   style: TextStyle(
                                     fontSize: 9,
                                     fontWeight: FontWeight.bold,
                                     color: player.isRetained ? Colors.amber[700] : Colors.green[700],
                                   ),
                                 ),
                               ],
                             );
                           },
                         ),
                      ],
                      // Wallet Info
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(label: 'Remaining', value: '₹${leagueTeam.wallet.remaining}', color: Colors.black),
                          _StatItem(label: 'Spent', value: '₹${leagueTeam.wallet.spent}', color: Colors.black),
                          _StatItem(label: 'Retained', value: '${leagueTeam.wallet.retainedCount}', color: Colors.amber[700]!),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _PlayersTab extends GetView<LeagueDetailController> {
  const _PlayersTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filter & Search Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            children: [
              TextField(
                onChanged: (val) => controller.playerSearch.value = val,
                decoration: InputDecoration(
                  hintText: 'Search players...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(label: 'All', value: 'all'),
                    _FilterChip(label: 'Available', value: 'available'),
                    _FilterChip(label: 'Auctioning', value: 'auctioning'),
                    _FilterChip(label: 'Sold', value: 'sold'),
                    _FilterChip(label: 'Unsold', value: 'unsold'),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Stats Summary
        Obx(() {
          final counts = controller.playerCounts.value;
          if (counts == null) return const SizedBox.shrink();
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MiniStat('Total', counts.total),
                _MiniStat('Sold', counts.sold, color: Colors.green),
                _MiniStat('Avail', counts.available, color: Colors.blue),
                _MiniStat('Unsold', counts.unsold, color: Colors.red),
              ],
            ),
          );
        }),

        // List
        Expanded(
          child: Obx(() {
            if (controller.isLoadingPlayers.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.players.isEmpty) {
              return const Center(child: Text('No players match your filter'));
            }
            
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.75,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: controller.players.length,
              itemBuilder: (context, index) {
                final player = controller.players[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey[100],
                              image: player.photo != null
                                  ? DecorationImage(
                                      image: NetworkImage(player.photo!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: player.photo == null
                                ? Center(child: Text(player.name[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)))
                                : null,
                          ),
                          if (player.isRetained)
                            const Positioned(
                              top: 0,
                              right: 0,
                              child: CircleAvatar(
                                radius: 10,
                                backgroundColor: Colors.amber,
                                child: Icon(Icons.star, size: 12, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        player.name.split(' ').first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      Text(
                        player.position,
                        style: TextStyle(color: Colors.grey[500], fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${player.price}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: player.status == 'sold' ? Colors.green[700] : Colors.grey[800],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

class _InfoTab extends GetView<LeagueDetailController> {
  const _InfoTab();

  @override
  Widget build(BuildContext context) {
    final league = controller.league;
    // Helper to safe string
    String str(dynamic val) => (val ?? '').toString();
    
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
               if (league['logo'] != null && str(league['logo']).isNotEmpty)
                 Container(
                   width: 80,
                   height: 80,
                   margin: const EdgeInsets.only(bottom: 16),
                   decoration: BoxDecoration(
                     color: Colors.grey[50],
                     borderRadius: BorderRadius.circular(20),
                     image: DecorationImage(
                       image: NetworkImage(str(league['logo'])),
                       fit: BoxFit.cover,
                     ),
                   ),
                 ),
               Text(
                 str(league['name']),
                 textAlign: TextAlign.center,
                 style: GoogleFonts.inter(
                   fontSize: 22,
                   fontWeight: FontWeight.bold,
                   color: const Color(0xFF1A1D1E),
                 ),
               ),
               const SizedBox(height: 8),
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                 decoration: BoxDecoration(
                   color: const Color(0xFFF0F3F9),
                   borderRadius: BorderRadius.circular(20),
                 ),
                 child: Text(
                   'Season ${str(league['season'])}',
                   style: GoogleFonts.inter(
                     fontSize: 14,
                     fontWeight: FontWeight.w600,
                     color: const Color(0xFF2B3A48),
                   ),
                 ),
               ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Key Details
        _DetailSection(
          title: 'General Info',
          children: [
            _DetailRow(icon: Icons.sports_esports, label: 'Game', value: str(league['game']?['name'] ?? 'Unknown')),
            _DetailRow(icon: Icons.location_on, label: 'Location', value: str(league['local_body']?['name'] ?? 'Unknown')),
            _DetailRow(icon: Icons.calendar_today, label: 'Start Date', value: str(league['start_date'] ?? 'TBA')),
            _DetailRow(icon: Icons.event, label: 'End Date', value: str(league['end_date'] ?? 'TBA')),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Stats
        _DetailSection(
          title: 'Participation',
          children: [
            _DetailRow(
              icon: Icons.groups, 
              label: 'Teams', 
              value: '${str(league['teams_count'])} / ${str(league['max_teams'])}',
            ),
             _DetailRow(
              icon: Icons.person, 
              label: 'Players Registered', 
              value: str(league['players_count']),
            ),
          ],
        ),

        const SizedBox(height: 16),
        
        // Fees
        _DetailSection(
          title: 'Fees',
          children: [
            _DetailRow(
              icon: Icons.monetization_on, 
              label: 'Team Reg. Fee', 
              value: '₹${str(league['team_reg_fee'])}',
              isMoney: true,
            ),
             _DetailRow(
              icon: Icons.payments, 
              label: 'Player Reg. Fee', 
              value: '₹${str(league['player_reg_fee'])}',
              isMoney: true,
            ),
          ],
        ),
        
        if (league['winner_team'] != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.white, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Winner',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        str(league['winner_team']['name']),
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 30),
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1D1E),
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isMoney;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isMoney = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF2B3A48)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: isMoney ? Colors.green[700] : const Color(0xFF1A1D1E),
                    fontWeight: isMoney ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10)),
      ],
    );
  }
}

class _FilterChip extends GetView<LeagueDetailController> {
  final String label;
  final String value;

  const _FilterChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Obx(() {
        final isSelected = controller.playerFilterStatus.value == value;
        return FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) controller.updatePlayerFilter(value);
          },
          selectedColor: const Color(0xFF2B3A48),
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2B3A48),
            fontSize: 12,
          ),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey[300]!),
          ),
          showCheckmark: false,
        );
      }),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MiniStat(this.label, this.value, {this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
