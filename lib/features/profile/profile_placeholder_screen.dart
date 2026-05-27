import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

class ProfilePlaceholderScreen extends StatelessWidget {
  final String title;

  const ProfilePlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: Column(
        children: [
          // Top bar
          Container(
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
                  title.toUpperCase(),
                  style: AppTypography.heading.copyWith(
                    fontSize: 16,
                    letterSpacing: 2.5,
                    color: AppColors.matteBlack,
                  ),
                ),
                const SizedBox(width: 22),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Center(
              child: Text(
                '$title — Coming Next',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.charcoal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
