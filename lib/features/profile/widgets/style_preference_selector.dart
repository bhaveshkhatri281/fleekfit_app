import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/profile_provider.dart';

class StylePreferenceSelector extends StatelessWidget {
  const StylePreferenceSelector({super.key});

  static const List<String> availableStyles = [
    'Minimal', 'Tailored', 'Relaxed', 'Monochrome',
    'Contemporary', 'Scandinavian', 'Street Minimal', 'Luxury Essentials'
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        final currentStyles = provider.profile?.preferredStyles ?? <String>[];

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: availableStyles.map((style) {
            final isSelected = currentStyles.contains(style);
            return GestureDetector(
              onTap: () {
                final updatedStyles = List<String>.from(currentStyles);
                if (isSelected) {
                  updatedStyles.remove(style);
                } else {
                  updatedStyles.add(style);
                }
                provider.updateProfile({'preferred_styles': updatedStyles});
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.matteBlack : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? AppColors.matteBlack : AppColors.divider,
                    width: 0.8,
                  ),
                  borderRadius: BorderRadius.circular(0),
                ),
                child: Text(
                  style,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? AppColors.softWhite : AppColors.charcoal,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
