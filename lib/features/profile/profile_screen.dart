import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../../admin/admin_route_guard.dart';
import '../../core/constants/app_typography.dart';
import '../auth/login_screen.dart';
import '../auth/providers/auth_provider.dart';
import 'providers/profile_provider.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/style_preference_selector.dart';
import 'screens/address_management_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/personal_information_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _handleLogout(BuildContext context) async {
    await context.read<AuthProvider>().signOut();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Consumer<ProfileProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.profile == null) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.matteBlack),
                  strokeWidth: 2,
                ),
              );
            }

            final profile = provider.profile;
            
            // Prioritize fullName, fallback to email handle, then to 'Profile'
            String displayName = 'Profile';
            if (profile?.fullName != null && profile!.fullName!.isNotEmpty) {
              displayName = profile.fullName!;
            } else if (profile?.email != null && profile!.email!.isNotEmpty) {
              displayName = profile.email!.split('@')[0];
            }

            final email = profile?.email ?? '';

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 60),
              child: Column(
                children: [
                  const SizedBox(height: 48),
                  const ProfileAvatar(radius: 56),
                  const SizedBox(height: 24),
                  Text(
                    displayName,
                    style: AppTypography.heading.copyWith(
                      fontSize: 22,
                      color: AppColors.matteBlack,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    email,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                  const SizedBox(height: 48),

                  _buildSettingsSection(context, 'ACCOUNT', [
                    _SettingsItem(
                      title: 'Personal Information',
                      onTap: () => _navigate(context, const PersonalInformationScreen()),
                    ),
                    _SettingsItem(
                      title: 'Style Preferences',
                      onTap: () => _showStylePreferencesModal(context),
                    ),
                    _SettingsItem(
                      title: 'Saved Addresses',
                      onTap: () => _navigate(context, const AddressManagementScreen()),
                    ),
                    _SettingsItem(
                      title: 'Order History',
                      onTap: () => _navigate(context, const OrdersScreen()),
                    ),
                  ]),
                  
                  if (provider.profile?.role == 'admin') ...[
                    const SizedBox(height: 32),
                    _buildSettingsSection(context, 'ADMINISTRATION', [
                      _SettingsItem(
                        title: 'Admin Dashboard',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AdminRouteGuard()),
                          );
                        },
                      ),
                    ]),
                  ],

                  const SizedBox(height: 32),
                  
                  _buildSettingsSection(context, 'PREFERENCES', [
                    _SettingsItem(
                      title: 'Notifications',
                      onTap: () {}, // Future step
                    ),
                    _SettingsItem(
                      title: 'Language & Region',
                      onTap: () {}, // Future step
                    ),
                  ]),

                  const SizedBox(height: 48),

                  GestureDetector(
                    onTap: () => _handleLogout(context),
                    child: Text(
                      'SIGN OUT',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, String title, List<_SettingsItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.divider, width: 0.8),
              bottom: BorderSide(color: AppColors.divider, width: 0.8),
            ),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final isLast = entry.key == items.length - 1;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    title: Text(
                      item.title,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.charcoal,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.mutedNeutral,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                    onTap: item.onTap,
                  ),
                  if (!isLast)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(height: 0.5, color: AppColors.divider),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _showStylePreferencesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.softWhite,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CURATE YOUR STYLE',
                    style: AppTypography.heading.copyWith(
                      fontSize: 16,
                      color: AppColors.matteBlack,
                      letterSpacing: 2.0,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, size: 24, color: AppColors.matteBlack),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Select aesthetics that resonate with you to personalize your recommendations.',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              const StylePreferenceSelector(),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsItem {
  final String title;
  final VoidCallback onTap;

  const _SettingsItem({required this.title, required this.onTap});
}
