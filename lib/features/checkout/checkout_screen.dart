import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../cart/cart_provider.dart';
import 'providers/checkout_provider.dart';
import 'order_success_screen.dart';

// ─── Delivery method data ───

class _DeliveryOption {
  final String name;
  final String duration;
  final double cost;

  const _DeliveryOption({
    required this.name,
    required this.duration,
    required this.cost,
  });
}

const _deliveryOptions = [
  _DeliveryOption(name: 'Standard Delivery', duration: '5 to 7 business days', cost: 0),
  _DeliveryOption(name: 'Express Delivery', duration: '2 to 3 business days', cost: 199),
];

// ─── Payment method data ───

enum _PaymentMethod { card, upi, netBanking, cod }

// ═══════════════════════════════════════════════════════
//  CHECKOUT SCREEN
// ═══════════════════════════════════════════════════════

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedDelivery = 0;
  _PaymentMethod _selectedPayment = _PaymentMethod.card;
  bool _summaryExpanded = false;

  // Card form controllers
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _cardholderController = TextEditingController();
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardholderController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  double get _shippingCost => _deliveryOptions[_selectedDelivery].cost;

  void _showPromoSnackbar() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invalid promo code',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.softWhite,
          ),
        ),
        backgroundColor: AppColors.matteBlack,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _placeOrder() async {
    final checkout = context.read<CheckoutProvider>();
    if (checkout.isProcessing) return;

    String paymentString = 'card';
    if (_selectedPayment == _PaymentMethod.upi) paymentString = 'upi';
    if (_selectedPayment == _PaymentMethod.netBanking) paymentString = 'net_banking';
    if (_selectedPayment == _PaymentMethod.cod) paymentString = 'cod';

    final order = await checkout.placeOrder(
      addressId: 'dummy_address_id', // Replace with selected address ID
      paymentMethod: paymentString,
    );

    if (order != null) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                OrderSuccessScreen(order: order),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    } else {
      if (mounted && checkout.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            checkout.errorMessage!,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.softWhite,
            ),
          ),
          backgroundColor: AppColors.matteBlack,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            _buildTopBar(context),
            _buildProgressIndicator(),
            Expanded(
              child: Consumer<CartProvider>(
                builder: (context, cart, _) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        _buildDeliveryAddress(),
                        const SizedBox(height: 28),
                        _buildDeliveryMethod(),
                        const SizedBox(height: 28),
                        _buildPaymentMethod(),
                        const SizedBox(height: 28),
                        _buildOrderSummary(cart),
                        const SizedBox(height: 20),
                        _buildPromoCode(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16),
      height: topPadding + 56,
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.arrow_back, size: 22, color: AppColors.matteBlack),
          ),
          Text(
            'CHECKOUT',
            style: AppTypography.heading.copyWith(
              fontSize: 18,
              letterSpacing: 3.0,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(width: 22),
        ],
      ),
    );
  }

  // ─── Progress Indicator ───

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
      child: Row(
        children: [
          _progressStep('BAG', completed: true),
          _progressLine(completed: true),
          _progressStep('DELIVERY', active: true),
          _progressLine(completed: false),
          _progressStep('PAYMENT'),
        ],
      ),
    );
  }

  Widget _progressStep(String label, {bool completed = false, bool active = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? AppColors.matteBlack
                : completed
                    ? AppColors.mutedNeutral
                    : Colors.transparent,
            border: Border.all(
              color: active
                  ? AppColors.matteBlack
                  : completed
                      ? AppColors.mutedNeutral
                      : AppColors.divider,
              width: 1.0,
            ),
          ),
          child: completed
              ? const Icon(Icons.check, size: 12, color: AppColors.softWhite)
              : active
                  ? const Icon(Icons.circle, size: 6, color: AppColors.softWhite)
                  : null,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.0,
            color: active
                ? AppColors.matteBlack
                : completed
                    ? AppColors.mutedNeutral
                    : AppColors.divider,
          ),
        ),
      ],
    );
  }

  Widget _progressLine({required bool completed}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Container(
          height: 0.8,
          color: completed ? AppColors.mutedNeutral : AppColors.divider,
        ),
      ),
    );
  }

  // ─── Section 1: Delivery Address ───

  Widget _buildDeliveryAddress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('DELIVERY ADDRESS'),
          const SizedBox(height: 14),

          // Address card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + DEFAULT pill
                Row(
                  children: [
                    Text(
                      'Bhavesh Sharma',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.mutedNeutral, width: 0.6),
                      ),
                      child: Text(
                        'DEFAULT',
                        style: GoogleFonts.manrope(
                          fontSize: 7,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                          color: AppColors.mutedNeutral,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Address lines
                Text(
                  '42, Brigade Road, Koramangala\nBengaluru, Karnataka 560034\nIndia',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Edit + Add New Address
          Row(
            children: [
              Text(
                'Edit',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 0.5,
                  height: 12,
                  color: AppColors.divider,
                ),
              ),
              Text(
                'Add New Address',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Section 2: Delivery Method ───

  Widget _buildDeliveryMethod() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('DELIVERY METHOD'),
          const SizedBox(height: 14),

          ...List.generate(_deliveryOptions.length, (index) {
            final option = _deliveryOptions[index];
            final isSelected = index == _selectedDelivery;
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < _deliveryOptions.length - 1 ? 10 : 0,
              ),
              child: GestureDetector(
                onTap: () => setState(() => _selectedDelivery = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? AppColors.matteBlack : AppColors.divider,
                      width: isSelected ? 1.0 : 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Radio circle
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppColors.matteBlack : AppColors.mutedNeutral,
                            width: 1.0,
                          ),
                        ),
                        child: isSelected
                            ? Center(
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.matteBlack,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),

                      // Name + Duration
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.name,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              option.duration,
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: AppColors.mutedNeutral,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Price
                      Text(
                        option.cost == 0 ? 'Free' : '₹${option.cost.toStringAsFixed(0)}',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.matteBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Section 3: Payment Method ───

  Widget _buildPaymentMethod() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('PAYMENT METHOD'),
          const SizedBox(height: 14),

          _paymentOption(
            _PaymentMethod.card,
            'Credit / Debit Card',
            Icons.credit_card_outlined,
          ),
          const SizedBox(height: 10),
          _paymentOption(
            _PaymentMethod.upi,
            'UPI',
            Icons.account_balance_wallet_outlined,
          ),
          const SizedBox(height: 10),
          _paymentOption(
            _PaymentMethod.netBanking,
            'Net Banking',
            Icons.account_balance_outlined,
          ),
          const SizedBox(height: 10),
          _paymentOption(
            _PaymentMethod.cod,
            'Cash on Delivery',
            Icons.local_shipping_outlined,
          ),
        ],
      ),
    );
  }

  Widget _paymentOption(_PaymentMethod method, String name, IconData icon) {
    final isSelected = _selectedPayment == method;

    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.matteBlack : AppColors.divider,
            width: isSelected ? 1.0 : 0.8,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Radio circle
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.matteBlack : AppColors.mutedNeutral,
                        width: 1.0,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.matteBlack,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),

                  // Name
                  Expanded(
                    child: Text(
                      name,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),

                  // Icon
                  Icon(icon, size: 20, color: AppColors.mutedNeutral),
                ],
              ),
            ),

            // Card form (only for credit/debit card)
            if (isSelected && method == _PaymentMethod.card)
              _buildCardForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        children: [
          Container(height: 0.5, color: AppColors.divider),
          const SizedBox(height: 16),

          _underlineField('CARD NUMBER', _cardNumberController, TextInputType.number),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _underlineField('EXPIRY DATE', _expiryController, TextInputType.datetime),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _underlineField('CVV', _cvvController, TextInputType.number),
              ),
            ],
          ),
          const SizedBox(height: 18),

          _underlineField('CARDHOLDER NAME', _cardholderController, TextInputType.name),
        ],
      ),
    );
  }

  Widget _underlineField(String label, TextEditingController controller, TextInputType keyboardType) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.0,
            color: AppColors.mutedNeutral,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.charcoal,
          ),
          cursorColor: AppColors.matteBlack,
          cursorWidth: 1.0,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.only(bottom: 8),
            border: InputBorder.none,
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.divider, width: 0.8),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.matteBlack, width: 1.0),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Section 4: Order Summary ───

  Widget _buildOrderSummary(CartProvider cart) {
    final shipping = _shippingCost;
    final subtotal = cart.pricing.subtotal;
    final tax = subtotal * 0.05;
    final total = subtotal + shipping + tax;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('ORDER SUMMARY'),
          const SizedBox(height: 14),

          // Collapsed summary card
          GestureDetector(
            onTap: () => setState(() => _summaryExpanded = !_summaryExpanded),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.divider, width: 0.8),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Thumbnail placeholders
                      ...cart.items.take(3).map((item) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Container(
                              width: 36,
                              height: 44,
                              color: item.product?.placeholderColor ?? AppColors.divider,
                            ),
                          )),
                      const SizedBox(width: 8),

                      // Item count
                      Expanded(
                        child: Text(
                          '${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'}',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),

                      // Chevron
                      AnimatedRotation(
                        turns: _summaryExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          size: 20,
                          color: AppColors.mutedNeutral,
                        ),
                      ),
                    ],
                  ),

                  // Expanded item list
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: _buildExpandedItems(cart),
                    crossFadeState: _summaryExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                    sizeCurve: Curves.easeInOut,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Summary rows
          _summaryRow('Subtotal', '₹${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 10),
          _summaryRow(
            'Shipping',
            shipping == 0 ? 'Free' : '₹${shipping.toStringAsFixed(0)}',
            valueColor: shipping == 0 ? AppColors.mutedNeutral : null,
          ),
          const SizedBox(height: 10),
          _summaryRow('Estimated Tax', '₹${tax.toStringAsFixed(0)}'),

          const SizedBox(height: 14),
          Container(height: 0.5, color: AppColors.divider),
          const SizedBox(height: 14),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.matteBlack,
                ),
              ),
              Text(
                '₹${total.toStringAsFixed(0)}',
                style: AppTypography.heading.copyWith(
                  fontSize: 20,
                  color: AppColors.matteBlack,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedItems(CartProvider cart) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(height: 0.5, color: AppColors.divider),
        ...cart.items.map((item) => Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Container(width: 36, height: 44, color: item.product?.placeholderColor ?? AppColors.divider),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product?.name ?? 'Unknown',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.charcoal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Size: ${item.variantId}  ×${item.quantity}',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: AppColors.mutedNeutral,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${((item.product?.price ?? 0) * item.quantity).toStringAsFixed(0)}',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.charcoal,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: valueColor ?? AppColors.charcoal,
          ),
        ),
      ],
    );
  }

  // ─── Promo Code ───

  Widget _buildPromoCode() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('PROMO CODE'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoController,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.charcoal,
                  ),
                  cursorColor: AppColors.matteBlack,
                  cursorWidth: 1.0,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(bottom: 10),
                    border: InputBorder.none,
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColors.divider, width: 0.8),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColors.matteBlack, width: 1.0),
                    ),
                    hintText: 'Enter code',
                    hintStyle: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedNeutral.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _showPromoSnackbar,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'APPLY',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.0,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Bottom Action Bar ───

  Widget _buildBottomBar(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 14,
        bottom: bottomPadding + 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Consumer<CheckoutProvider>(
              builder: (context, checkout, _) {
                return TextButton(
                  onPressed: _placeOrder,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.matteBlack,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: checkout.isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.softWhite),
                          ),
                        )
                      : Text(
                          'PLACE ORDER',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 3.0,
                            color: AppColors.softWhite,
                          ),
                        ),
                );
              }
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Secured by 256-bit SSL encryption',
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ───

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 9,
        fontWeight: FontWeight.w500,
        letterSpacing: 3.0,
        color: AppColors.mutedNeutral,
      ),
    );
  }
}
