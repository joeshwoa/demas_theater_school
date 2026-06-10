import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/responsive/breakpoints.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/attendance/cubit/attendance_scan_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) => const AttendanceScannerScreen();
}

class AttendanceScannerScreen extends StatelessWidget {
  const AttendanceScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AttendanceScanCubit(
        waveRepository: getIt(),
        attendanceRepository: getIt(),
        profileRepository: getIt(),
        lessonRepository: getIt(),
      )..loadWaves(),
      child: const _AttendanceScannerView(),
    );
  }
}

class _AttendanceScannerView extends StatefulWidget {
  const _AttendanceScannerView();

  @override
  State<_AttendanceScannerView> createState() => _AttendanceScannerViewState();
}

class _AttendanceScannerViewState extends State<_AttendanceScannerView> {
  final _manualController = TextEditingController();
  MobileScannerController? _scannerController;

  @override
  void dispose() {
    _manualController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scannerHeight = Breakpoints.isMobileContext(context) ? 280.0 : 360.0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.attendance)),
      backgroundColor: AppColors.background,
      body: BlocConsumer<AttendanceScanCubit, AttendanceScanState>(
        listener: (context, state) {
          if (state.scanResult?.success == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.attendanceRecorded)),
            );
          } else if (state.scanResult?.success == false) {
            final err = state.scanResult?.error;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  err == 'already_recorded'
                      ? l10n.alreadyRecorded
                      : l10n.invalidQr,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  DropdownButtonFormField<String>(
                    value: state.selectedWaveId,
                    decoration: InputDecoration(labelText: l10n.wave),
                    items: state.waves
                        .map(
                          (w) => DropdownMenuItem(
                            value: w.id,
                            child: Text(w.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        context.read<AttendanceScanCubit>().selectWave(v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: state.selectedWaveLessonId,
                    decoration: InputDecoration(labelText: l10n.selectLesson),
                    items: state.waveLessons
                        .map(
                          (wl) => DropdownMenuItem(
                            value: wl.id,
                            child: Text(
                              wl.lessonTemplate != null
                                  ? LocaleHelper.localizedField(
                                      context: context,
                                      ar: wl.lessonTemplate!.titleAr,
                                      en: wl.lessonTemplate!.titleEn,
                                    )
                                  : wl.id.substring(0, 8),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        context.read<AttendanceScanCubit>().selectWaveLesson(v);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  if (state.selectedWaveLessonId != null) ...[
                    Text(
                      l10n.scanQr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kIsWeb ? l10n.scanQrWebHint : l10n.scanQrHint,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                        ),
                        height: scannerHeight,
                        child: MobileScanner(
                          controller:
                              _scannerController ??= MobileScannerController(),
                          onDetect: (capture) {
                            final code = capture.barcodes.firstOrNull?.rawValue;
                            if (code != null) {
                              context.read<AttendanceScanCubit>().scanQr(code);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    l10n.enterQrManually,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _manualController,
                    decoration: InputDecoration(
                      hintText: l10n.scanQrHint,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check_circle),
                        onPressed: () {
                          final token = _manualController.text.trim();
                          if (token.isNotEmpty) {
                            context.read<AttendanceScanCubit>().scanQr(token);
                          }
                        },
                      ),
                    ),
                    onSubmitted: (token) {
                      if (token.trim().isNotEmpty) {
                        context.read<AttendanceScanCubit>().scanQr(token.trim());
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
