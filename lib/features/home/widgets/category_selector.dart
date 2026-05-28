import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../models/category_model.dart';
import '../providers/product_provider.dart';

class CategorySelector extends StatelessWidget {
  final List<CategoryModel> categories;

  const CategorySelector({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final activeId = provider.activeCategoryId;

        return SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              final isAll = index == 0;
              final category = isAll ? null : categories[index - 1];
              final label = isAll ? 'ALL' : category!.name.toUpperCase();
              final isActive = isAll ? activeId == null : activeId == category!.id;

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () {
                    provider.setCategoryFilter(
                      isAll ? null : category!.id,
                      isAll ? 'All' : category!.name,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.matteBlack : AppColors.softWhite,
                      borderRadius: BorderRadius.circular(4),
                      border: isActive
                          ? null
                          : Border.all(color: AppColors.divider, width: 0.8),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.8,
                          color: isActive ? AppColors.softWhite : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
