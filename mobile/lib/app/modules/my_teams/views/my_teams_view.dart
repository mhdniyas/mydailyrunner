import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../widgets/floating_bottom_nav.dart';
import '../controllers/my_teams_controller.dart';

class MyTeamsView extends GetView<MyTeamsController> {
  const MyTeamsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF8F9FE),
      body: DefaultTabController(
        length: 3,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 160.0,
                floating: false,
                pinned: true,
                elevation: 0,
                flexibleSpace: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4c40f7), Color(0xFF7e59f5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: FlexibleSpaceBar(
                    centerTitle: true,
                    titlePadding: const EdgeInsets.only(bottom: 60), // Space for TabBar
                    title: Text(
                      'My Teams',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                    background: Stack(
                      children: [
                        Positioned(
                          left: -30,
                          top: 20,
                          child: RotationTransition(
                            turns: const AlwaysStoppedAnimation(-15 / 360),
                            child: Icon(
                              Icons.groups_3_rounded,
                              size: 180,
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(60),
                  child: Container(
                    height: 50,
                    margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TabBar(
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      labelColor: const Color(0xFF4c40f7),
                      unselectedLabelColor: Colors.white.withOpacity(0.9),
                      labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                      unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: "Owned"),
                        Tab(text: "Player"),
                        Tab(text: "Requests"),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                _buildTeamList(controller.ownedTeams, "No owned teams", isOwned: true),
                _buildTeamList(controller.playerTeams, "No teams as player"),
                _buildTeamList(controller.requestedTeams, "No pending requests"),
              ],
            );
          }),
        ),
      ),
      bottomNavigationBar: const FloatingBottomNav(currentIndex: 2),
    );
  }

  Widget _buildTeamList(List<dynamic> teams, String emptyMessage, {bool isOwned = false}) {
    if (teams.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Icon(Icons.groups_2_outlined, size: 64, color: Colors.grey[300]),
             const SizedBox(height: 16),
             Text(emptyMessage, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: teams.length,
      itemBuilder: (context, index) {
        final team = teams[index];
        final actualTeam = isOwned ? team : (team['league_team']?['team'] ?? team);
        final leagueName = isOwned 
             ? (team['league_teams']?.isNotEmpty == true ? team['league_teams'][0]['league']['name'] : 'No League')
             : (team['league_team']?['league']?['name'] ?? 'Unknown League');
        
        return _buildTeamCard(actualTeam, leagueName, isOwned ? "Owner" : (team['status'] ?? 'Member').toString().toUpperCase());
      },
    );
  }

  Widget _buildTeamCard(dynamic team, String leagueName, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Navigate to team detail
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Team Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F3F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.1)),
                  ),
                  child: team['logo'] != null 
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          team['logo'], 
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.shield_outlined, color: Colors.grey, size: 30);
                          },
                        ),
                      )
                    : const Icon(Icons.shield_outlined, color: Colors.grey, size: 30),
                ),
                const SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              team['name'] ?? 'Team Name',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A1D1E),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildStatusBadge(status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.emoji_events_outlined, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              leagueName,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (team['home_ground'] != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 14, color: Colors.grey[500]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                team['home_ground']['name'] ?? 'Ground',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    
    switch(status.toUpperCase()) {
      case 'OWNER':
        bg = const Color(0xFF4c40f7).withOpacity(0.1);
        text = const Color(0xFF4c40f7);
        break;
      case 'SOLD':
      case 'RETAINED':
      case 'AVAILABLE':
      case 'ACTIVE': // Assuming active for now
        bg = Colors.green.withOpacity(0.1);
        text = Colors.green;
        break;
      case 'PENDING':
        bg = Colors.orange.withOpacity(0.1);
        text = Colors.orange;
        break;
      default:
        bg = Colors.grey.withOpacity(0.1);
        text = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: text),
      ),
    );
  }
}
