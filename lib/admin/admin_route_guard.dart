import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/profile/providers/profile_provider.dart';
import '../../features/auth/login_screen.dart';
import 'dashboard/admin_dashboard_screen.dart';

class AdminRouteGuard extends StatelessWidget {
  const AdminRouteGuard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        final profile = profileProvider.profile;
        
        // If still loading, show empty
        if (profileProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If no profile or not admin, bounce back
        if (profile == null || profile.role != 'admin') {
          // Delay navigation to avoid build phase errors
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          });
          return const Scaffold(backgroundColor: Colors.white);
        }

        return const AdminDashboardScreen();
      },
    );
  }
}
