import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../home/home_screen.dart';
import 'order_model.dart';
import 'order_detail_screen.dart';

// ─── Filter tabs ───

const _filterTabs = ['All', 'Active', 'Delivered', 'Cancelled'];

// ═══════════════════════════════════════════════════════
//  ORDERS SCREEN
// ═══════════════════════════════════════════════════════

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  int _activeFilter = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filterTabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _activeFilter = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<OrderModel> get _filteredOrders {
    switch (_activeFilter) {
      case 1: // Active
        return sampleOrders
            .where((o) =>
                o.status == OrderStatus.processing ||
                o.status == OrderStatus.shipped)
            .toList();
      case 2: // Delivered
        return sampleOrders
            .where((o) => o.status == OrderStatus.delivered)
            .toList();
      case 3: // Cancelled
        return sampleOrders
            .where((o) => o.status == OrderStatus.cancelled)
            .toList();
      default: // All
        return sampleOrders;
    }
  }

  void _openOrderDetail(OrderModel order) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            OrderDetailScreen(order: order),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _filteredOrders;

    return Column(
      children: [
        _buildTopBar(context),
        _buildFilterTabs(),
        Expanded(
          child: filteredOrders.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  itemCount: filteredOrders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    return _OrderCard(
                      order: filteredOrders[index],
                      onTap: () => _openOrderDetail(filteredOrders[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: Center(
          child: Text(
            'MY ORDERS',
            style: AppTypography.heading.copyWith(
              fontSize: 18,
              letterSpacing: 3.0,
              color: AppColors.matteBlack,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Filter Tabs ───

  Widget _buildFilterTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: false,
        indicatorColor: AppColors.matteBlack,
        indicatorWeight: 1.5,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelColor: AppColors.matteBlack,
        unselectedLabelColor: AppColors.mutedNeutral,
        labelStyle: GoogleFonts.manrope(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.8,
        ),
        unselectedLabelStyle: GoogleFonts.manrope(
          fontSize: 10,
          fontWeight: FontWeight.w400,
          letterSpacing: 1.8,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 12),
        tabs: _filterTabs
            .map((label) => Tab(
                  height: 40,
                  text: label.toUpperCase(),
                ))
            .toList(),
      ),
    );
  }

  // ─── Empty State ───

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: AppColors.mutedNeutral.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No orders yet.',
              style: AppTypography.heading.copyWith(
                fontSize: 22,
                color: AppColors.matteBlack,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your future purchases will appear here.',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedNeutral,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: () => HomeScreen.switchTab(context, 0),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.matteBlack,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text(
                  'START SHOPPING',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.0,
                    color: AppColors.softWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  ORDER CARD
// ═══════════════════════════════════════════════════════

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  Color _statusBgColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.processing:
        return const Color(0xFFE8E0D0);
      case OrderStatus.shipped:
        return const Color(0xFFDDE5ED);
      case OrderStatus.delivered:
        return const Color(0xFFDEEADE);
      case OrderStatus.cancelled:
        return const Color(0xFFF0DEDE);
    }
  }

  Color _statusTextColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.processing:
        return AppColors.charcoal;
      case OrderStatus.shipped:
        return const Color(0xFF4A5A6A);
      case OrderStatus.delivered:
        return const Color(0xFF4A6A4A);
      case OrderStatus.cancelled:
        return const Color(0xFF6A4A4A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Order number + Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order ${order.id}',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.matteBlack,
                  ),
                ),
                Text(
                  order.date,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 2: Item thumbnails
            Row(
              children: [
                ...order.items.take(3).map((item) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Container(
                        width: 40,
                        height: 50,
                        color: item.imageColor,
                      ),
                    )),
                if (order.items.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      '+${order.items.length - 3} more',
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 3: Total + Status pill
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.charcoal,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  color: _statusBgColor(order.status),
                  child: Text(
                    order.statusLabel,
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.5,
                      color: _statusTextColor(order.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 4: Divider + View Details
            Container(height: 0.5, color: AppColors.divider),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'View Details',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
