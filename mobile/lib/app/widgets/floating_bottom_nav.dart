import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../routes/app_pages.dart';

class FloatingBottomNav extends StatelessWidget {
  final int currentIndex;

  const FloatingBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItem(
                label: 'Home',
                icon: Icons.home_rounded,
                isActive: currentIndex == 0,
                onTap: () {
                  if (currentIndex != 0) Get.offAllNamed(Routes.HOME);
                },
              ),
              _NavItem(
                label: 'Leagues',
                icon: Icons.emoji_events_rounded,
                isActive: currentIndex == 1,
                onTap: () {
                   if (currentIndex != 1) Get.offAllNamed(Routes.MY_LEAGUES);
                },
              ),
              _NavItem(
                label: 'Teams',
                icon: Icons.groups_2_rounded,
                isActive: currentIndex == 2,
                onTap: () {
                   if (currentIndex != 2) Get.offAllNamed(Routes.MY_TEAMS);
                },
              ),
              _NavItem(
                label: 'Auctions',
                icon: Icons.gavel_rounded,
                isActive: currentIndex == 3,
                onTap: () {
                  if (currentIndex != 3) Get.toNamed(Routes.AUCTIONS_LIVE);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }


}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: isActive
            ? BoxDecoration(
                color: const Color(0xFFF0F3F9),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF2B3A48) : Colors.grey[400],
              size: 24,
            ),
            if (isActive) ...[
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: const Color(0xFF2B3A48),
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
