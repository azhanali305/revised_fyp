import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/routine_task_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../services/routine_notification_service.dart';
import '../../l10n/app_localizations.dart';

// 'Medication' / 'Meal' / 'Hygiene' / 'Exercise' / 'Appointment' / 'Other'
// are the canonical (English) values stored on RoutineTaskModel.category —
// lookup keys, not display text.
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

class CaregiverAddRoutinePage extends StatefulWidget {
  /// Pass null to add a new task, or an existing task to edit it.
  final RoutineTaskModel? task;

  const CaregiverAddRoutinePage({super.key, this.task});

  @override
  State<CaregiverAddRoutinePage> createState() => _CaregiverAddRoutinePageState();
}

class _CaregiverAddRoutinePageState extends State<CaregiverAddRoutinePage> {
  final categories = const [
    ('Medication', Icons.medication_rounded, AppColors.danger, AppColors.dangerLight),
    ('Meal', Icons.restaurant_rounded, AppColors.accent, AppColors.accentLight),
    ('Hygiene', Icons.clean_hands_rounded, AppColors.primary, AppColors.primaryLight),
    ('Exercise', Icons.directions_walk_rounded, AppColors.success, AppColors.successLight),
    ('Appointment', Icons.event_rounded, AppColors.caregiver, AppColors.caregiverLight),
    ('Other', Icons.task_alt_rounded, AppColors.textSecondary, AppColors.divider),
  ];
  String selectedCategory = 'Medication';
  TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);
  bool repeatDaily = true;
  bool notifyEnabled = true;
  bool _isSaving = false;
  final titleController = TextEditingController();

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _loadExistingTask();
  }

  /// Fills the form with the saved values when editing.
  void _loadExistingTask() {
    final task = widget.task;
    if (task == null) return;

    titleController.text = task.title;
    selectedCategory = task.category;
    selectedTime = TimeOfDay(hour: task.hour, minute: task.minute);
    repeatDaily = task.repeatDaily;
    notifyEnabled = task.notifyEnabled;
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: selectedTime);
    if (picked != null && mounted) setState(() => selectedTime = picked);
  }

  Future<void> _saveTask() async {
    final l10n = AppLocalizations.of(context)!;
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.enterTaskName)));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final existing = widget.task;
      final patientId = existing?.patientId ??
          await PatientLookupService.getCurrentPatientId();
      if (patientId == null) {
        throw Exception('No patient found for this caregiver yet.');
      }

      final task = RoutineTaskModel(
        // Keep the same id and creation date when editing.
        id: existing?.id ?? PatientDataService.newId(),
        patientId: patientId,
        title: titleController.text.trim(),
        category: selectedCategory,
        hour: selectedTime.hour,
        minute: selectedTime.minute,
        repeatDaily: repeatDaily,
        notifyEnabled: notifyEnabled,
        createdAt: existing?.createdAt ?? DateTime.now(),
      );

      if (isEditing) {
        await PatientDataService.updateRoutineTask(task);
        // Remove the old reminder so the old time no longer alerts.
        await RoutineNotificationService.cancel(widget.task!);
      } else {
        await PatientDataService.addRoutineTask(task);
      }

      if (task.notifyEnabled) {
        await RoutineNotificationService.schedule(task);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.couldSaveTask(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SimpleTopBar(
        title: isEditing ? l10n.editRoutineTask : l10n.addRoutineTask,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.task, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: titleController,
                decoration: InputDecoration(hintText: l10n.eGMorningMedicine),
              ),
              const SizedBox(height: 22),

              Text(l10n.category, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: categories.map((c) {
                  final selected = selectedCategory == c.$1;
                  return ChoiceChip(
                    label: Text(_categoryLabel(l10n, c.$1)),
                    avatar: Icon(c.$2, size: 18, color: selected ? Colors.white : c.$3),
                    selected: selected,
                    onSelected: (_) => setState(() => selectedCategory = c.$1),
                    selectedColor: c.$3,
                    backgroundColor: c.$4,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : c.$3,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      side: BorderSide.none,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),

              Text(l10n.time, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              AppListCard(
                onTap: _pickTime,
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.access_time_rounded, color: AppColors.primary, background: AppColors.primaryLight),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(selectedTime.format(context), style: Theme.of(context).textTheme.titleMedium),
                    ),
                    Text(
                      l10n.change,
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              AppListCard(
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.repeat_rounded, color: AppColors.caregiver, background: AppColors.caregiverLight),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.repeatDaily, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            l10n.taskRepeatsEveryDayTime,
                            maxLines: 2,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: repeatDaily,
                      activeTrackColor: AppColors.caregiver,
                      onChanged: (v) => setState(() => repeatDaily = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              AppListCard(
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.notifications_active_rounded, color: AppColors.success, background: AppColors.successLight),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.sendNotification, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            l10n.patientGetsReminderAlert,
                            maxLines: 2,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: notifyEnabled,
                      activeTrackColor: AppColors.success,
                      onChanged: (v) => setState(() => notifyEnabled = v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              BigPrimaryButton(
                label: _isSaving ? l10n.saving : l10n.saveTask,
                icon: Icons.check_rounded,
                color: AppColors.accent,
                onTap: _isSaving ? () {} : _saveTask,
              ),
            ],
          ),
        ),
      ),
    );
  }
}