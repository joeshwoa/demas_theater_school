import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/admin/users/cubit/user_management_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/enums.dart';
import 'package:demas_school/shared/widgets/admin_form_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _role = UserRole.student;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<UserManagementCubit>();
    final ok = await cubit.createUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _nameController.text.trim(),
      role: _role,
    );

    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).success)),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.createUser)),
      body: BlocConsumer<UserManagementCubit, UserManagementState>(
        listener: (context, state) {
          if (state.errorMessage != null &&
              state.status == UserManagementStatus.loaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          final isSaving = state.status == UserManagementStatus.saving;

          return AdminFormLayout(
            children: [
              Text(
                l10n.createUserSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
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
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: l10n.email),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? l10n.error : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: l10n.password,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.length < 6 ? l10n.error : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<UserRole>(
                      value: _role,
                      decoration: InputDecoration(labelText: l10n.accountType),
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
                      onChanged: isSaving
                          ? null
                          : (v) => setState(() => _role = v ?? UserRole.student),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: isSaving ? null : () => _submit(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.ctaBlack,
                  foregroundColor: AppColors.textOnDark,
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.createUser),
              ),
            ],
          );
        },
      ),
    );
  }
}

class CreateUserRoute extends StatelessWidget {
  const CreateUserRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserManagementCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
        levelRepository: getIt(),
      ),
      child: const CreateUserScreen(),
    );
  }
}
