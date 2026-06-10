import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/auth/cubit/auth_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/enums.dart';
import 'package:demas_school/shared/repositories/profile_repository.dart';
import 'package:demas_school/shared/repositories/storage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  Gender? _gender;
  Uint8List? _imageBytes;
  String? _imageName;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated && authState.profile != null) {
      final p = authState.profile!;
      _nameController.text = p.fullName ?? '';
      if (p.age != null) _ageController.text = '${p.age}';
      _addressController.text = p.address ?? '';
      _phoneController.text = p.phone ?? '';
      _gender = p.gender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _imageName = file.name;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _gender == null) {
      if (_gender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).selectGender)),
        );
      }
      return;
    }

    setState(() => _saving = true);
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      String? avatarUrl;

      if (_imageBytes != null && _imageName != null) {
        avatarUrl = await getIt<StorageRepository>().uploadAvatar(
          userId: userId,
          fileName: _imageName!,
          bytes: _imageBytes!,
        );
      }

      await getIt<ProfileRepository>().updateProfile(
        userId: userId,
        fullName: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        gender: _gender!,
        avatarUrl: avatarUrl,
      );

      if (!mounted) return;
      await context.read<AuthCubit>().refreshProfile();
      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthCubit>().state;
    final existingAvatar = authState is AuthAuthenticated
        ? authState.profile?.avatarUrl
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.completeProfile)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.completeProfileSubtitle,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.mint,
                    backgroundImage: _imageBytes != null
                        ? MemoryImage(_imageBytes!)
                        : existingAvatar != null
                            ? CachedNetworkImageProvider(existingAvatar)
                            : null,
                    child: _imageBytes == null && existingAvatar == null
                        ? const Icon(Icons.add_a_photo, size: 32)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l10n.profilePhoto,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: l10n.fullName),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? l10n.error : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.age),
                      validator: (v) {
                        final age = int.tryParse(v ?? '');
                        if (age == null || age < 5 || age > 120) {
                          return l10n.invalidAge;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(labelText: l10n.phone),
                      validator: (v) =>
                          v == null || v.trim().length < 8 ? l10n.error : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      decoration: InputDecoration(labelText: l10n.address),
                      maxLines: 2,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? l10n.error : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Gender>(
                      value: _gender,
                      decoration: InputDecoration(labelText: l10n.gender),
                      items: Gender.values
                          .map(
                            (g) => DropdownMenuItem(
                              value: g,
                              child: Text(_genderLabel(l10n, g)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: AppColors.ctaBlack,
                        foregroundColor: AppColors.textOnDark,
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _genderLabel(AppLocalizations l10n, Gender gender) => switch (gender) {
        Gender.male => l10n.genderMale,
        Gender.female => l10n.genderFemale,
        Gender.other => l10n.genderOther,
        Gender.preferNotToSay => l10n.genderPreferNotToSay,
      };
}
