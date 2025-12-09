import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: GoogleFonts.inter(
            color: const Color(0xFF1A1D1E),
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1A1D1E)),
            onPressed: controller.fetchProfile,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value != null) {
          return _ErrorState(
            message: controller.error.value!,
            onRetry: controller.fetchProfile,
          );
        }

        final user = controller.user.value;
        if (user == null) {
          return _ErrorState(
            message: 'No user data available.',
            onRetry: controller.fetchProfile,
          );
        }

        final name = (user['name'] ?? '').toString();
        final email = (user['email'] ?? '').toString();
        final mobile = (user['mobile'] ?? '').toString();
        final countryCode = (user['country_code'] ?? '').toString();
        final phone = [
          if (countryCode.isNotEmpty) countryCode,
          if (mobile.isNotEmpty) mobile,
        ].join(' ');
        final roleNames = (user['roles'] as List<dynamic>?)
                ?.map((r) => r['name'])
                .whereType<String>()
                .toList() ??
            [];
        
        final photo = user['photo'] as String?;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              // Avatar
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(color: Colors.white, width: 4),
                         image: photo != null ? DecorationImage(image: NetworkImage(photo), fit: BoxFit.cover) : null,
                      ),
                      child: photo == null ? Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2B3A48),
                          ),
                        ),
                      ) : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: controller.updateProfileImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1565C0),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Name
              Text(
                name.isNotEmpty ? name : 'Unknown User',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1D1E),
                ),
              ),
              const SizedBox(height: 4),
              // Role Chips
              if (roleNames.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: roleNames.map((role) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFBBDEFB)),
                      ),
                      child: Text(
                        role,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1565C0),
                        ),
                      ),
                    );
                  }).toList(),
                ),

              const SizedBox(height: 40),

              // Details Section
              Container(
                decoration: BoxDecoration(
                   color: Colors.white,
                   borderRadius: BorderRadius.circular(20),
                   boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                   ]
                ),
                child: Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.email_outlined,
                      title: 'Email',
                      value: email.isNotEmpty ? email : 'No email',
                    ),
                    const Divider(height: 1, indent: 60),
                    _ProfileTile(
                      icon: Icons.phone_outlined,
                      title: 'Mobile',
                      value: phone.isNotEmpty ? phone : 'No mobile',
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
               Container(
                decoration: BoxDecoration(
                   color: Colors.white,
                   borderRadius: BorderRadius.circular(20),
                   boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                   ]
                ),
                child: Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      value: '',
                      onTap: () {},
                      isAction: true,
                    ),
                     const Divider(height: 1, indent: 60),
                    _ProfileTile(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      value: '',
                      onTap: () {},
                       isAction: true,
                    ),
                     const Divider(height: 1, indent: 60),
                     _ProfileTile(
                      icon: Icons.logout_rounded,
                      title: 'Logout',
                      value: '',
                      onTap: () => Get.find<AuthController>().logout(),
                      isAction: true,
                       color: Colors.red,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  final bool isAction;
  final Color? color;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
    this.isAction = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (color ?? const Color(0xFF2B3A48)).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? const Color(0xFF2B3A48), size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color ?? const Color(0xFF1A1D1E),
        ),
      ),
      trailing: isAction 
          ? Icon(Icons.chevron_right, color: Colors.grey[400]) 
          : Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[600],
              ),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
