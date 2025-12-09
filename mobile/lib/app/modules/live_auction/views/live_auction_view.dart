import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../widgets/floating_bottom_nav.dart';
import '../../../data/services/auth_service.dart';
import '../controllers/live_auction_controller.dart';

class LiveAuctionView extends GetView<LiveAuctionController> {
  const LiveAuctionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
       final isAuctioneer = controller.isAuctioneer.value;
       final tabCount = isAuctioneer ? 2 : 1;
       
       return DefaultTabController(
        length: tabCount,
        child: Scaffold(
          extendBody: true,
          backgroundColor: const Color(0xFFF3F4F6), 
          appBar: AppBar(
            title: Text(controller.leagueName.toUpperCase(), 
              style: GoogleFonts.inter(color: Colors.black87, fontWeight: FontWeight.bold, letterSpacing: 1.0)
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: const BackButton(color: Colors.black87),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.blue),
                onPressed: () => controller.refreshData(),
              )
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: TabBar(
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.blue,
                tabs: [
                  const Tab(text: "OVERVIEW"),
                  if (isAuctioneer) const Tab(text: "BID FOR TEAM"),
                ],
              ),
            ),
          ),
          body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : Builder(builder: (context) { // Builder to access TabController if needed, or just standard flow
                final state = controller.currentState.value;
                final currentPlayer = state?['current_player'];
                final currentBid = state?['current_bid'];
                
                return TabBarView(
                  children: [
                    // Tab 1: Overview
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Current Player', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1F2937))),
                              if (currentPlayer != null)
                               Container(
                                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                 decoration: BoxDecoration(
                                   color: Colors.white,
                                   borderRadius: BorderRadius.circular(20),
                                   boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]
                                 ),
                                 child: Text('BASE PRICE ₹${currentPlayer['base_price']}', style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 12)),
                               )
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text('Live roster updates refresh in real-time', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 16),
      
                          // Player Card (Blue)
                          if (currentPlayer != null)
                            _buildPlayerCard(currentPlayer, currentBid)
                          else 
                            _buildWaitingCard(),
      
                          const SizedBox(height: 24),
                          
                          // Search Bar
                          TextField(
                            onChanged: (val) => controller.searchQuery.value = val,
                            decoration: InputDecoration(
                              hintText: 'Search teams or players...',
                              hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                              prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.blue, width: 1.5)),
                            ),
                          ),
      
                          const SizedBox(height: 24),
                          
                          // Teams Section
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Text("Teams & Squads", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ),
                          const SizedBox(height: 12),
                          _buildTeamsList(),
                          
                          const SizedBox(height: 30),
                          
                          // Recent Bids Section (Last 5)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.0),
                            child: Text("Last 5 Sold Players", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ),
                          const SizedBox(height: 12),
                          _buildRecentBidsList(),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
      
                    // Tab 2: Bid for Team (only if auctioneer)
                    if (isAuctioneer)
                      _buildBidTab(currentPlayer, currentBid),
                  ],
                );
            }),
          bottomNavigationBar: const FloatingBottomNav(currentIndex: 3),
        ),
      );
    });
  }

  Widget _buildBidTab(Map<String, dynamic>? player, Map<String, dynamic>? bid) {
    if (player == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer_off_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text("No active player auction", style: GoogleFonts.inter(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Large Player Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B), // Dark slate
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: Column(
              children: [
                _buildAvatar(player['photo'], radius: 80, fallbackIcon: Icons.person, backgroundColor: Colors.white10),
                const SizedBox(height: 20),
                Text(
                  player['name'] ?? '',
                  style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                Text(
                  player['position']?.toUpperCase() ?? 'PLAYER',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.blue[400], letterSpacing: 1.2),
                ),
                const SizedBox(height: 30),
                
                // Current Bid Display
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white12)
                  ),
                  child: Column(
                    children: [
                      Text("CURRENT HIGHEST BID", style: GoogleFonts.inter(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(
                        '₹ ${bid != null ? bid['amount'] : player['base_price']}',
                        style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.greenAccent),
                      ),
                      if (bid != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          "Held by ${bid['team_name']}", 
                          style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                          maxLines: 1, overflow: TextOverflow.ellipsis
                        ),
                      ]
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Bid Controls
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text("Place Your Bid", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                
                Obx(() {
                  final nextBid = controller.nextBidAmount;
                  return SizedBox(
                     height: 56,
                     child: ElevatedButton(
                       onPressed: controller.placeBid,
                       style: ElevatedButton.styleFrom(
                         backgroundColor: Get.theme.primaryColor,
                         foregroundColor: Colors.white,
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                         elevation: 4,
                         shadowColor: Get.theme.primaryColor.withOpacity(0.4),
                       ),
                       child: Text('BID ₹$nextBid', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                     ),
                   );
                }),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),
                Text(
                  "Note: Bidding determines the price you pay for this player. Ensure you have sufficient team balance.",
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingCard() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
        ]
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer, color: Colors.white, size: 48),
            SizedBox(height: 16),
            Text('WAITING FOR NEXT PLAYER', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerCard(Map<String, dynamic> player, Map<String, dynamic>? bid) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF1E40AF)] // Deeper Premium Blue Gradient
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 12)),
          const BoxShadow(color: Colors.white, blurRadius: 0, spreadRadius: 4) // Clean white border
        ]
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                 decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                 child: const Row(
                   children: [
                     Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                     SizedBox(width: 6),
                     Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                   ],
                 ),
               ),
               Text(player['position']?.toUpperCase() ?? 'PLAYER', style: const TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Player Image
              _buildAvatar(player['photo'], radius: 60, fallbackIcon: Icons.person, backgroundColor: Colors.black12),
              const SizedBox(width: 20),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player['name'] ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12)
                      ),
                      child: const Text('CURRENT BID', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹ ${bid != null ? bid['amount'] : player['base_price']}',
                      style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))]),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 20),
          // Footer Pills
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               if (bid != null)
                 Container(
                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                   decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(20)),
                   child: Row(
                     children: [
                       const Icon(Icons.circle, color: Colors.greenAccent, size: 10),
                       const SizedBox(width: 8),
                       Text('Leading: ${bid['team_name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                     ],
                   ),
                 )
               else
                 Container(
                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                   decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(20)),
                   child: const Text('No active bids', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                 ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTeamsList() {
    return Obx(() {
      if (controller.filteredTeams.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text("No teams found", style: GoogleFonts.inter(color: Colors.grey)),
          ),
        );
      }
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(), // Important for nesting
        padding: EdgeInsets.zero, // Remove default padding
        itemCount: controller.filteredTeams.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final team = controller.filteredTeams[index];
          
          int safeParseInt(dynamic value) {
            if (value is int) return value;
            if (value is String) return int.tryParse(value) ?? 0;
            if (value is double) return value.toInt();
            return 0;
          }
          
          double safeParseDouble(dynamic value) {
             if (value is double) return value;
             if (value is int) return value.toDouble();
             if (value is String) return double.tryParse(value) ?? 0.0;
             return 0.0;
          }

          final soldCount = safeParseInt(team['sold_players_count']);
          final retainedCount = safeParseInt(team['retained_players_count']);
          final needs = safeParseInt(team['players_needed']);
          final reserve = safeParseDouble(team['reserve_amount']);
          final maxBid = safeParseDouble(team['max_bid_cap']);
          final wallet = safeParseDouble(team['wallet_balance']);

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // Blue Header
                Container(
                  padding: const EdgeInsets.all(20),
                  color: const Color(0xFF3B82F6), // Strong Blue
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAvatar(
                            team['logo'], 
                            radius: 28, 
                            fallbackText: team['name'][0], 
                            backgroundColor: Colors.white
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(team['name'], 
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text('${soldCount + retainedCount} Players', 
                                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                const SizedBox(height: 8),
                                SingleChildScrollView( // Fix chip overflow
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _buildSmallPill(Icons.star, 'Retained $retainedCount', Colors.orangeAccent),
                                      const SizedBox(width: 8),
                                      _buildSmallPill(Icons.shopping_bag, 'Bought $soldCount', Colors.cyanAccent),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('₹ ${wallet.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                              const Text('Balance', style: TextStyle(color: Colors.white70, fontSize: 10)),
                              const SizedBox(height: 8),
                              Text('Needs $needs | Reserve ₹ ${reserve.toInt()}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                              Text('Max bid now ₹ ${maxBid.toInt()}', style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                
                // White Body - Rosters
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Retained Players Section
                      if (team['roster'] != null && (team['roster'] as List).any((p) => p['status'] == 'retained' || p['status'] == 'RETAINED')) ...[
                        const Row(
                          children: [
                            Icon(Icons.star, size: 16, color: Colors.amber),
                            SizedBox(width: 8),
                            Text('RETAINED PLAYERS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber, letterSpacing: 1.0)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...(team['roster'] as List).where((p) => p['status'] == 'retained' || p['status'] == 'RETAINED').map((player) {
                          return Container(
                             margin: const EdgeInsets.only(bottom: 8),
                             padding: const EdgeInsets.all(12),
                             decoration: BoxDecoration(
                               color: const Color(0xFFF8FAFC), // Very light grey
                               borderRadius: BorderRadius.circular(12),
                               boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))]
                             ),
                             child: Row(
                               children: [
                                 _buildAvatar(player['photo'], radius: 18, fallbackText: player['name'][0], backgroundColor: Colors.blue[100]),
                                 const SizedBox(width: 12),
                                 Expanded(
                                   child: Column(
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     children: [
                                       Text(player['name']?.toUpperCase() ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                                       Text(player['position'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                     ],
                                   ),
                                 ),
                                 // Display Price for Retained Players too
                                 Text('₹${player['price']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 15))
                               ],
                             ),
                          );
                        }).toList(),
                        const SizedBox(height: 20),
                      ],

                      // Auction Wins Section
                      const Row(
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 16, color: Colors.green),
                          SizedBox(width: 8),
                          Text('AUCTION WINS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green, letterSpacing: 1.0)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      if (team['roster'] != null && (team['roster'] as List).any((p) => p['status'] == 'sold' || p['status'] == 'SOLD'))
                        ...(team['roster'] as List).where((p) => p['status'] == 'sold' || p['status'] == 'SOLD').map((player) {
                          return Container(
                             margin: const EdgeInsets.only(bottom: 8),
                             padding: const EdgeInsets.all(12),
                             decoration: BoxDecoration(
                               color: const Color(0xFFF8FAFC),
                               borderRadius: BorderRadius.circular(12),
                               boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))]
                             ),
                             child: Row(
                               children: [
                                 _buildAvatar(player['photo'], radius: 18, fallbackText: player['name'][0], backgroundColor: Colors.blue[100]),
                                 const SizedBox(width: 12),
                                 Expanded(
                                   child: Column(
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     children: [
                                       Text(player['name']?.toUpperCase() ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                                       Text(player['position'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                     ],
                                   ),
                                 ),
                                 Text('₹${player['price']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 15))
                               ],
                             ),
                          );
                        }).toList()
                      else
                         const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text("No auction wins yet", style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)),
                        ),
                        
                      const Divider(height: 30),
                      // Stats Footer
                      // Calculate Total Spent
                      Builder(builder: (context) {
                         // Use backend provided total_spent for consistency (includes retained players accurately)
                         double spent = (team['total_spent'] is num) ? (team['total_spent'] as num).toDouble() : 0.0;
                         
                         // Fallback manual calculation if API doesn't send it yet (safety)
                         if (team['total_spent'] == null && team['roster'] != null) {
                           for (var p in (team['roster'] as List)) {
                              spent += (p['price'] is num) ? (p['price'] as num).toDouble() : 0.0;
                           }
                         }
                         
                         double avg = (soldCount + retainedCount) > 0 ? spent / (soldCount + retainedCount) : 0;
                         
                         return Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text('Spent: ₹${spent.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                             Text('Avg: ₹${avg.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                           ],
                         );
                      })
                    ],
                  ),
                )
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildRecentBidsList() {
    return Obx(() {
      if (controller.recentBids.isEmpty) return const Center(child: Text("No sold players yet"));
      // Take last 5
      final bids = controller.recentBids.take(5).toList();
      
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20), 
        itemCount: bids.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final bid = bids[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))]
            ),
            child: Row(
              children: [
                _buildAvatar(null, radius: 24, fallbackIcon: Icons.person, backgroundColor: Colors.blue[50]),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bid['player_name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.shield, size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text('${bid['team_name']}', 
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                              maxLines: 1, overflow: TextOverflow.ellipsis
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${bid['amount']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.green)),
                    const SizedBox(height: 4),
                    Text(bid['time'] ?? '', style: TextStyle(color: Colors.grey[400], fontSize: 11)),
                  ],
                )
              ],
            ),
          );
        }
      );
    });
  }

  Widget _buildAvatar(String? photoUrl, {required double radius, IconData? fallbackIcon, String? fallbackText, Color? backgroundColor}) {
    final url = _getImageUrl(photoUrl);
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? Colors.grey[200],
      child: ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: url != null
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: fallbackText != null 
                        ? Text(fallbackText, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: radius))
                        : Icon(fallbackIcon ?? Icons.person, size: radius, color: Colors.grey),
                    );
                  },
                )
              : Center(
                  child: fallbackText != null 
                    ? Text(fallbackText, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: radius))
                    : Icon(fallbackIcon ?? Icons.person, size: radius, color: Colors.grey),
                ),
        ),
      ),
    );
  }

  Widget _buildSmallPill(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String? _getImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return '${AuthService.imageBaseUrl}${path.startsWith('/') ? '' : '/'}$path';
  }
}
