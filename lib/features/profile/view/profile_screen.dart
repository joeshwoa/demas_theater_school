import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/attendance/view/user_qr_screen.dart';
import 'package:demas_school/features/auth/cubit/auth_cubit.dart';
import 'package:demas_school/shared/repositories/profile_repository.dart';
import 'package:demas_school/shared/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _name;
  String? _email;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await getIt<ProfileRepository>().getCurrentProfile();
    if (!mounted) return;
    setState(() {
      _name = profile?.fullName;
      _email = profile?.email;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.mint,
            child: Text(
              (_name?.isNotEmpty == true ? _name![0] : '?').toUpperCase(),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _name ?? '',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(_email ?? '', style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.qr_code_2),
            title: Text(l10n.myQrCode),
            trailing: const Icon(Icons.chevron_left),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            tileColor: AppColors.surface,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UserQrScreen()),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text(l10n.logout, style: const TextStyle(color: AppColors.error)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            tileColor: AppColors.surface,
            onTap: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
    );
  }
}
