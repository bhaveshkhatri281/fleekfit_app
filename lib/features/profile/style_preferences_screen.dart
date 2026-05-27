import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

// ─── Data ───

const _styleTags = [
  'Minimal', 'Classic', 'Streetwear', 'Formal',
  'Casual', 'Workwear', 'Evening', 'Resort',
];

const _topSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
const _bottomSizes = ['28', '30', '32', '34', '36'];

class _ColorOption {
  final String name;
  final Color color;
  const _ColorOption(this.name, this.color);
}

const _colorOptions = [
  _ColorOption('Black', Color(0xFF1A1A1A)),
  _ColorOption('White', Color(0xFFF0F0F0)),
  _ColorOption('Beige', Color(0xFFE8E0D0)),
  _ColorOption('Navy', Color(0xFF2C3E50)),
  _ColorOption('Brown', Color(0xFF6B4E3D)),
  _ColorOption('Olive', Color(0xFF6B705C)),
  _ColorOption('Gray', Color(0xFF9A9A9A)),
  _ColorOption('Burgundy', Color(0xFF722F37)),
];

// ═══════════════════════════════════════════════════════
//  STYLE PREFERENCES SCREEN
// ═══════════════════════════════════════════════════════

class StylePreferencesScreen extends StatefulWidget {
  const StylePreferencesScreen({super.key});

  @override
  State<StylePreferencesScreen> createState() => _StylePreferencesScreenState();
}

class _StylePreferencesScreenState extends State<StylePreferencesScreen> {
  final Set<String> _selectedStyles = {'Minimal', 'Classic'};
  final Set<String> _selectedTopSizes = {'M'};
  final Set<String> _selectedBottomSizes = {'32'};
  final Set<String> _selectedColors = {'Black', 'Beige'};

  void _save() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Preferences saved',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.softWhite,
          ),
        ),
        backgroundColor: AppColors.matteBlack,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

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
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back, size: 22, color: AppColors.matteBlack),
                ),
                Text(
                  'STYLE PREFERENCES',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Intro
                  Center(
                    child: Text(
                      'Help us curate your\nperfect wardrobe.',
                      style: AppTypography.heading.copyWith(
                        fontSize: 22,
                        color: AppColors.matteBlack,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Style tags
                  _sectionLabel('YOUR STYLE'),
                  const SizedBox(height: 14),
                  _buildStyleTags(),
                  const SizedBox(height: 32),

                  // Sizes
                  _sectionLabel('YOUR SIZES'),
                  const SizedBox(height: 14),
                  Text(
                    'Tops',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildSizeRow(_topSizes, _selectedTopSizes),
                  const SizedBox(height: 16),
                  Text(
                    'Bottoms',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildSizeRow(_bottomSizes, _selectedBottomSizes),
                  const SizedBox(height: 32),

                  // Colors
                  _sectionLabel('YOUR PREFERRED COLORS'),
                  const SizedBox(height: 14),
                  _buildColorRow(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Save button
          Container(
            padding: EdgeInsets.only(
              left: 24, right: 24, top: 14, bottom: bottomPadding + 14,
            ),
            decoration: const BoxDecoration(
              color: AppColors.softWhite,
              border: Border(
                top: BorderSide(color: AppColors.divider, width: 0.5),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: _save,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.matteBlack,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text(
                  'SAVE PREFERENCES',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.0,
                    color: AppColors.softWhite,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Style Tags ───

  Widget _buildStyleTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _styleTags.map((tag) {
        final isSelected = _selectedStyles.contains(tag);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) {
              _selectedStyles.remove(tag);
            } else {
              _selectedStyles.add(tag);
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.matteBlack : AppColors.softWhite,
              border: isSelected
                  ? null
                  : Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Text(
              tag,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.5,
                color: isSelected ? AppColors.softWhite : AppColors.mutedNeutral,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Size Row ───

  Widget _buildSizeRow(List<String> sizes, Set<String> selected) {
    return Row(
      children: sizes.map((size) {
        final isSelected = selected.contains(size);
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() {
              if (isSelected) {
                selected.remove(size);
              } else {
                selected.add(size);
              }
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.matteBlack : AppColors.softWhite,
                border: isSelected
                    ? null
                    : Border.all(color: AppColors.divider, width: 0.8),
              ),
              child: Center(
                child: Text(
                  size,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: isSelected ? AppColors.softWhite : AppColors.charcoal,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Color Row ───

  Widget _buildColorRow() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _colorOptions.map((opt) {
        final isSelected = _selectedColors.contains(opt.name);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) {
              _selectedColors.remove(opt.name);
            } else {
              _selectedColors.add(opt.name);
            }
          }),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: opt.color,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.matteBlack
                        : AppColors.divider,
                    width: isSelected ? 2.0 : 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                opt.name,
                style: GoogleFonts.manrope(
                  fontSize: 8,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
            ],
          ),
        );
      }).toList(),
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
