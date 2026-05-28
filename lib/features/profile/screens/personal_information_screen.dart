import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile_avatar.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() => _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>().profile;
    _nameController = TextEditingController(text: profile?.fullName ?? '');
    _phoneController = TextEditingController(text: profile?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    final provider = context.read<ProfileProvider>();
    final success = await provider.updateProfile({
      'full_name': _nameController.text.trim(),
      'phone_number': _phoneController.text.trim(),
    });

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully', style: TextStyle(color: AppColors.softWhite)),
            backgroundColor: AppColors.matteBlack,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Update failed', style: const TextStyle(color: AppColors.softWhite)),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      appBar: AppBar(
        backgroundColor: AppColors.softWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.matteBlack),
        title: Text(
          'Personal Information',
          style: AppTypography.heading.copyWith(fontSize: 18),
        ),
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          final profile = provider.profile;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        const ProfileAvatar(radius: 48),
                        const SizedBox(height: 16),
                        Text(
                          'Tap to change avatar',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedNeutral,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),

                  _buildTextFieldLabel('FULL NAME'),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.matteBlack)),
                    ),
                    style: AppTypography.body,
                    validator: (v) => v != null && v.trim().isEmpty ? 'Name cannot be empty' : null,
                  ),
                  const SizedBox(height: 32),

                  _buildTextFieldLabel('PHONE NUMBER'),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.matteBlack)),
                    ),
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: 32),

                  _buildTextFieldLabel('EMAIL (READ ONLY)'),
                  TextFormField(
                    initialValue: profile?.email ?? '',
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider)),
                    ),
                    style: AppTypography.body.copyWith(color: AppColors.mutedNeutral),
                  ),
                  const SizedBox(height: 64),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.matteBlack,
                        foregroundColor: AppColors.softWhite,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                      child: provider.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: AppColors.softWhite, strokeWidth: 2),
                            )
                          : Text(
                              'SAVE CHANGES',
                              style: AppTypography.label.copyWith(
                                color: AppColors.softWhite,
                                letterSpacing: 2.0,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextFieldLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: AppColors.mutedNeutral,
      ),
    );
  }
}
