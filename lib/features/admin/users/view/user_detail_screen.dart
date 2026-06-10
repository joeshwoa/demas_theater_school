import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/gender_helper.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/users/cubit/user_management_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/enums.dart';
import 'package:demas_school/shared/models/profile.dart';
import 'package:demas_school/shared/repositories/storage_repository.dart';
import 'package:demas_school/shared/widgets/admin_form_layout.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class UserDetailRoute extends StatelessWidget {
  const UserDetailRoute({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserManagementCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
        levelRepository: getIt(),
      )..loadUserDetail(userId),
      child: UserDetailScreen(userId: userId),
    );
  }
}

class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({super.key, required this.userId});

  final String userId;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  Gender? _gender;
  UserRole _role = UserRole.student;
  Uint8List? _imageBytes;
  String? _imageName;
  String? _avatarUrl;
  bool _initialized = false;
  String? _waveId;
  String? _levelId;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _populate(Profile profile, UserManagementState state) {
    _nameController.text = profile.fullName ?? '';
    _ageController.text = profile.age != null ? '${profile.age}' : '';
    _addressController.text = profile.address ?? '';
    _phoneController.text = profile.phone ?? '';
    _gender = profile.gender;
    _role = profile.role;
    _avatarUrl = profile.avatarUrl;

    final enrollment = state.enrollmentByUserId[profile.id];
    final waveIds = state.waves.map((w) => w.id).toSet();
    final levelIds = state.levels.map((l) => l.id).toSet();
    _waveId = enrollment?.waveId != null && waveIds.contains(enrollment!.waveId)
        ? enrollment.waveId
        : state.waves.isNotEmpty
            ? state.waves.first.id
            : null;
    _levelId = enrollment?.levelId != null && levelIds.contains(enrollment!.levelId)
        ? enrollment.levelId
        : state.levels.isNotEmpty
            ? state.levels.first.id
            : null;
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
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

  Future<void> _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<UserManagementCubit>();
    String? avatarUrl = _avatarUrl;

    if (_imageBytes != null && _imageName != null) {
      avatarUrl = await getIt<StorageRepository>().uploadAvatar(
        userId: widget.userId,
        fileName: _imageName!,
        bytes: _imageBytes!,
      );
    }

    final ageText = _ageController.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);
    final address = _addressController.text.trim();
    final phone = _phoneController.text.trim();
    final profileCompleted = _nameController.text.trim().isNotEmpty &&
        age != null &&
        address.isNotEmpty &&
        phone.isNotEmpty &&
        _gender != null;

    final ok = await cubit.updateUserProfile(
      userId: widget.userId,
      fullName: _nameController.text.trim(),
      age: age,
      address: address.isEmpty ? null : address,
      phone: phone.isEmpty ? null : phone,
      gender: _gender,
      role: _role,
      avatarUrl: avatarUrl,
      profileCompleted: profileCompleted,
    );

    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).success)),
      );
      setState(() {
        _avatarUrl = avatarUrl;
        _imageBytes = null;
        _imageName = null;
      });

      if (_role == UserRole.student && _waveId != null) {
        await cubit.enrollUser(
          waveId: _waveId!,
          userId: widget.userId,
          levelId: _levelId,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<UserManagementCubit, UserManagementState>(
      listener: (context, state) {
        if (state.errorMessage != null &&
            state.status == UserManagementStatus.loaded) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final profile = state.selectedProfile;
        if (profile != null && !_initialized) {
          _populate(profile, state);
          _initialized = true;
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.userDetails),
            actions: [
              if (state.status == UserManagementStatus.saving)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                TextButton(
                  onPressed: profile == null ? null : () => _save(context),
                  child: Text(l10n.save),
                ),
            ],
          ),
          body: AsyncStateView(
            isLoading: state.status == UserManagementStatus.loading,
            error: state.status == UserManagementStatus.error
                ? state.errorMessage
                : null,
            isEmpty: profile == null,
            onRetry: () =>
                context.read<UserManagementCubit>().loadUserDetail(widget.userId),
            child: profile == null
                ? const SizedBox.shrink()
                : AdminFormLayout(
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: CircleAvatar(
                            radius: 56,
                            backgroundColor: AppColors.mint,
                            backgroundImage: _imageBytes != null
                                ? MemoryImage(_imageBytes!)
                                : _avatarUrl != null
                                    ? CachedNetworkImageProvider(_avatarUrl!)
                                    : null,
                            child: _imageBytes == null && _avatarUrl == null
                                ? Text(
                                    (profile.fullName?.isNotEmpty == true
                                            ? profile.fullName![0]
                                            : profile.email[0])
                                        .toUpperCase(),
                                    style: const TextStyle(fontSize: 32),
                                  )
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
                      const SizedBox(height: 8),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            InputDecorator(
                              decoration: InputDecoration(
                                labelText: l10n.email,
                                filled: true,
                                fillColor: AppColors.surface,
                              ),
                              child: Text(profile.email),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameController,
                              decoration:
                                  InputDecoration(labelText: l10n.fullName),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? l10n.error
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: l10n.age),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(labelText: l10n.phone),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _addressController,
                              decoration:
                                  InputDecoration(labelText: l10n.address),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<Gender>(
                              value: _gender,
                              decoration:
                                  InputDecoration(labelText: l10n.gender),
                              items: Gender.values
                                  .map(
                                    (g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(GenderHelper.label(l10n, g)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<UserRole>(
                              value: _role,
                              decoration:
                                  InputDecoration(labelText: l10n.accountType),
                              items: [
                                DropdownMenuItem(
                                  value: UserRole.student,
                                  child: Text(l10n.studentAccount),
                                ),
                                DropdownMenuItem(
                                  value: UserRole.admin,
                                  child: Text(l10n.adminAccount),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _role = v ?? UserRole.student),
                            ),
                          ],
                        ),
                      ),
                      if (_role == UserRole.student) ...[
                        const Divider(height: 32),
                        Text(
                          l10n.assignWaveLevel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        if (state.waves.isEmpty)
                          Text(l10n.noData)
                        else ...[
                          DropdownButtonFormField<String>(
                            value: _waveId,
                            decoration: InputDecoration(labelText: l10n.wave),
                            items: state.waves
                                .map(
                                  (w) => DropdownMenuItem(
                                    value: w.id,
                                    child: Text(w.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _waveId = v),
                          ),
                          const SizedBox(height: 12),
                          if (state.levels.isNotEmpty)
                            DropdownButtonFormField<String>(
                              value: _levelId,
                              decoration:
                                  InputDecoration(labelText: l10n.level),
                              items: state.levels
                                  .map(
                                    (l) => DropdownMenuItem(
                                      value: l.id,
                                      child: Text(
                                        LocaleHelper.localizedField(
                                          context: context,
                                          ar: l.titleAr,
                                          en: l.titleEn,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _levelId = v),
                            ),
                        ],
                      ],
                      const SizedBox(height: 8),
                      _StatusChips(profile: profile, state: state),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: state.status == UserManagementStatus.saving
                            ? null
                            : () => _save(context),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: AppColors.ctaBlack,
                          foregroundColor: AppColors.textOnDark,
                        ),
                        child: Text(l10n.save),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.profile, required this.state});

  final Profile profile;
  final UserManagementState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enrollment = state.enrollmentByUserId[profile.id];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(
          label: Text(
            profile.isAdmin ? l10n.adminAccount : l10n.studentAccount,
          ),
        ),
        Chip(
          label: Text(
            profile.profileCompleted
                ? l10n.profileComplete
                : l10n.profileIncomplete,
          ),
          backgroundColor: profile.profileCompleted
              ? AppColors.accentGreen.withValues(alpha: 0.15)
              : AppColors.warning.withValues(alpha: 0.15),
        ),
        if (profile.isStudent && enrollment == null)
          Chip(
            label: Text(l10n.awaitingAssignmentTitle),
            backgroundColor: AppColors.warning.withValues(alpha: 0.15),
          ),
        if (enrollment?.waveName != null)
          Chip(
            label: Text('${l10n.wave}: ${enrollment!.waveName}'),
          ),
      ],
    );
  }
}
