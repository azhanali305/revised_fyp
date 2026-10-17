import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/routine_task_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/routine_notification_service.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter/services.dart';

const _categoryStyles = {
  'Medication': (Icons.medication_rounded, AppColors.danger, AppColors.dangerLight),
  'Meal': (Icons.restaurant_rounded, AppColors.accent, AppColors.accentLight),
  'Hygiene': (Icons.clean_hands_rounded, AppColors.primary, AppColors.primaryLight),
  'Exercise': (Icons.directions_walk_rounded, AppColors.success, AppColors.successLight),
  'Appointment': (Icons.event_rounded, AppColors.caregiver, AppColors.caregiverLight),
  'Other': (Icons.task_alt_rounded, AppColors.textSecondary, AppColors.divider),
};

// 'Medication' / 'Meal' / etc. are the canonical (English) values stored on
// RoutineTaskModel.category — lookup keys, not display text.
String _categoryLabel(AppLocalizations l10n, String category) {
  switch (category) {
    case 'Medication':
      return l10n.medication;
    case 'Meal':
      return l10n.meal;
    case 'Hygiene':
      return l10n.hygiene;
    case 'Exercise':
      return l10n.exercise;
    case 'Appointment':
      return l10n.appointment;
    case 'Other':
      return l10n.other;
    default:
      return category;
  }
}

class RoutineAlarmScreen extends StatelessWidget {
  final RoutineTaskModel task;
  const RoutineAlarmScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = _categoryStyles[task.category] ??
        (Icons.task_alt_rounded, AppColors.textSecondary, AppColors.divider);
    final categoryLabel = _categoryLabel(l10n, task.category);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: style.$3,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(style.$1, size: 56, color: style.$2),
                ),
                const SizedBox(height: 28),
                // Caregiver-entered task title — not translated.
                Text(
                  task.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$categoryLabel · ${task.formattedTime}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 48),
                IntrinsicHeight(
                  child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                          side: BorderSide(color: style.$2),
                        ),
                        onPressed: () async {
                          await RoutineNotificationService.snooze(
                            task,
                            const Duration(minutes: 5),
                          );
                          if (context.mounted) Navigator.of(context).pop();
                        },
                        child: Text(
                          l10n.snoozeMin,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(color: style.$2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: style.$2,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                        ),
                        onPressed: () async {
                          await PatientDataService.setRoutineTaskDone(
                              task.patientId, task.id, true);
                          if (context.mounted){
                            SystemNavigator.pop();
                            }
                        },
                        child: Text(
                          l10n.done,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}