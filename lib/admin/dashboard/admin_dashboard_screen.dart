import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../providers/admin_provider.dart';
import '../products/admin_products_screen.dart';
import '../inventory/admin_inventory_screen.dart';
import '../orders/admin_orders_screen.dart';
import '../collections/admin_collections_screen.dart';
import '../media/admin_media_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AdminProvider(),
      child: Scaffold(
        backgroundColor: AppColors.softWhite,
        body: Row(
          children: [
            // Minimal Sidebar
            Container(
              width: 260,
              decoration: const BoxDecoration(
                color: AppColors.softWhite,
                border: Border(right: BorderSide(color: AppColors.divider)),
              ),
              child: const _AdminSidebar(),
            ),
            // Content Canvas
            const Expanded(
              child: _AdminContentArea(),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar();

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Row(
                children: [
                  const Icon(Icons.star, size: 16, color: AppColors.matteBlack),
                  const SizedBox(width: 8),
                  Text(
                    'FLEEKFIT ADMIN',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SidebarItem(
              title: 'Overview',
              icon: Icons.dashboard_outlined,
              isActive: provider.activeTab == AdminTab.overview,
              onTap: () => provider.setActiveTab(AdminTab.overview),
            ),
            _SidebarItem(
              title: 'Products',
              icon: Icons.inventory_2_outlined,
              isActive: provider.activeTab == AdminTab.products,
              onTap: () => provider.setActiveTab(AdminTab.products),
            ),
            _SidebarItem(
              title: 'Inventory',
              icon: Icons.warehouse_outlined,
              isActive: provider.activeTab == AdminTab.inventory,
              onTap: () => provider.setActiveTab(AdminTab.inventory),
            ),
            _SidebarItem(
              title: 'Orders',
              icon: Icons.shopping_bag_outlined,
              isActive: provider.activeTab == AdminTab.orders,
              onTap: () => provider.setActiveTab(AdminTab.orders),
            ),
            _SidebarItem(
              title: 'Collections',
              icon: Icons.auto_awesome_mosaic_outlined,
              isActive: provider.activeTab == AdminTab.collections,
              onTap: () => provider.setActiveTab(AdminTab.collections),
            ),
            _SidebarItem(
              title: 'Media Assets',
              icon: Icons.perm_media_outlined,
              isActive: provider.activeTab == AdminTab.media,
              onTap: () => provider.setActiveTab(AdminTab.media),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(24),
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(), // Return to app
                child: Text(
                  'RETURN TO APP',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: AppColors.mutedNeutral,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.title,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: isActive ? AppColors.warmBeige.withValues(alpha: 0.3) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? AppColors.matteBlack : AppColors.mutedNeutral,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppColors.matteBlack : AppColors.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminContentArea extends StatelessWidget {
  const _AdminContentArea();

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, provider, _) {
        switch (provider.activeTab) {
          case AdminTab.overview:
            return const _OverviewPanel();
          case AdminTab.products:
            return const AdminProductsScreen();
          case AdminTab.inventory:
            return const AdminInventoryScreen();
          case AdminTab.orders:
            return const AdminOrdersScreen();
          case AdminTab.collections:
            return const AdminCollectionsScreen();
          case AdminTab.media:
            return const AdminMediaScreen();
        }
      },
    );
  }
}

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Operational Overview',
            style: AppTypography.heading.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            'Live metrics and system status.',
            style: AppTypography.body,
          ),
          const SizedBox(height: 48),
          // Elegant Stats Grid
          Row(
            children: [
              _StatCard(title: 'Active Orders', value: '14'),
              const SizedBox(width: 24),
              _StatCard(title: 'Low Stock Alerts', value: '3', isAlert: true),
              const SizedBox(width: 24),
              _StatCard(title: 'Live Products', value: '128'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final bool isAlert;

  const _StatCard({
    required this.title,
    required this.value,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          border: Border.all(
            color: isAlert ? Colors.red.withValues(alpha: 0.3) : AppColors.divider,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: AppColors.mutedNeutral,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 32,
                fontWeight: FontWeight.w300,
                color: isAlert ? Colors.red : AppColors.matteBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
