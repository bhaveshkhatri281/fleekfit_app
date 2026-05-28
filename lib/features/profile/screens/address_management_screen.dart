import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

class AddressManagementScreen extends StatelessWidget {
  const AddressManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                children: [
                  _buildAddressCard(
                    name: 'Bhavesh Sharma',
                    address: '42, Brigade Road, Koramangala\nBengaluru, Karnataka 560034\nIndia',
                    isDefault: true,
                  ),
                  const SizedBox(height: 16),
                  _buildAddAddressButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const SizedBox(
              width: 56,
              height: 56,
              child: Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.matteBlack),
            ),
          ),
          Text(
            'ADDRESSES',
            style: AppTypography.heading.copyWith(
              fontSize: 14,
              letterSpacing: 4.0,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(width: 56), // Balance
        ],
      ),
    );
  }

  Widget _buildAddressCard({
    required String name,
    required String address,
    bool isDefault = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: isDefault ? AppColors.matteBlack : AppColors.divider, width: isDefault ? 1.0 : 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.charcoal,
                ),
              ),
              if (isDefault)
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
          const SizedBox(height: 12),
          Text(
            address,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'EDIT',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppColors.matteBlack,
                ),
              ),
              const SizedBox(width: 24),
              Text(
                'REMOVE',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppColors.mutedNeutral,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddAddressButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Center(
        child: Text(
          '+ ADD NEW ADDRESS',
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.0,
            color: AppColors.matteBlack,
          ),
        ),
      ),
    );
  }
}
