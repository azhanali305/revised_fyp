import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/routine_task_model.dart';
import '../../models/patient_model.dart';
import '../../services/patient_data_service.dart';
import '../../l10n/app_localizations.dart';
import '../sign_in_screen.dart';
import 'patient_memory_page.dart';
import 'patient_calming_page.dart';
import 'patient_routine_page.dart';
import 'where_am_i_page.dart';
import 'face_scan_page.dart';

class _Tile {
  final IconData icon;
  final String Function(AppLocalizations) label;
  final Color color;
  final Color background;
  final Widget Function() page;
  const _Tile(this.icon, this.label, this.color, this.background, this.page);
}

const _categoryIcons = {
  'Medication': Icons.medication_rounded,
  'Meal': Icons.restaurant_rounded,
  'Hygiene': Icons.clean_hands_rounded,
  'Exercise': Icons.directions_walk_rounded,
  'Appointment': Icons.event_rounded,
};

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> with WidgetsBindingObserver {
  String? _patientName;
  String? _caregiverName;
  List<RoutineTaskModel> _routineTasks = [];

  int _tapCount = 0;
  Timer? _tapTimer;
  Timer? _dashboardTimer;

  final _tiles = [
    _Tile(Icons.photo_outlined, (l) => l.myMemories, AppColors.primary, AppColors.primaryLight, () => const PatientMemoryPage()),
    _Tile(Icons.spa_outlined, (l) => l.calmDown, AppColors.success, AppColors.successLight, () => const PatientCalmingPage()),
    _Tile(Icons.event_note_outlined, (l) => l.myRoutine, AppColors.accent, AppColors.accentLight, () => const PatientRoutinePage()),
    _Tile(Icons.location_on_outlined, (l) => l.whereAmI, AppColors.caregiver, AppColors.caregiverLight, () => const WhereAmIPage()),
    _Tile(Icons.face_outlined, (l) => l.who, AppColors.danger, AppColors.dangerLight, () => const FaceScanPage()),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDashboardData();
    // Refresh periodically so the reminder banner advances once the
    // current reminder's time passes.
    _dashboardTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tapTimer?.cancel();
    _dashboardTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDashboard();
    }
  }

  Future<void> _loadDashboardData() async {
    final patientId = PatientDataService.getActivePatientId();
    if (patientId == null) {
      if (mounted) setState(() => _routineTasks = []);
      return;
    }

    // Local data is always available (even offline) — show it right away.
    _routineTasks = PatientDataService.getRoutineTasks(patientId);
    var profile = PatientDataService.getPatientProfile(patientId);
    if (profile != null && profile.fullName.isNotEmpty) {
      _patientName = profile.fullName;
    }
    if (mounted) setState(() {});

    try {
      final patientDoc = await FirebaseFirestore.instance
          .collection('patients')
          .doc(patientId)
          .get();
      final data = patientDoc.data();
      if (data != null) {
        final fetchedName = data['fullName'] as String?;
        if (fetchedName != null && fetchedName.isNotEmpty && mounted) {
          setState(() => _patientName = fetchedName);
        }

        try {
          profile = PatientModel.fromMap(data);
          await PatientDataService.savePatientProfile(profile!);
        } catch (_) {

        }
      }
    } catch (_) {
    }

    if (profile?.caregiverId.isNotEmpty == true) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('caregivers')
            .doc(profile!.caregiverId)
            .get();
        final name = doc.data()?['name'] as String?;
        if (name != null && name.isNotEmpty && mounted) {
          setState(() => _caregiverName = name);
        }
      } catch (_) {
      }
    }
  }

  Future<void> _refreshDashboard() => _loadDashboardData();

  Future<void> _navigateAndRefresh(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    await _refreshDashboard();
  }

  String _greeting(AppLocalizations l10n, int hour) {
    if (hour >= 5 && hour < 12) {
      return l10n.goodMorning;
    }
    if (hour >= 12 && hour < 17) {
      return l10n.goodAfternoon;
    }
    if (hour >= 17 && hour < 21) {
      return l10n.goodEvening;
    }
    return l10n.goodNight;
  }

  Icon _timeIcon(int hour){
    if (hour >= 5 && hour < 12) {
      return Icon(Icons.wb_twilight, color: Colors.amber, size: 30,);
    }
    if (hour >= 12 && hour < 17) {
      return Icon(Icons.wb_sunny , color: Colors.orange,size: 30,);
    }
    if (hour >= 17 && hour < 21) {
      return Icon(Icons.nights_stay , color: Colors.deepPurple,size: 30,);
    }
    return Icon(Icons.bedtime , color: Colors.indigo, size: 30,);
  }

  String _formattedDate(AppLocalizations l10n, DateTime date) {
    final weekdays = [
      l10n.monday, l10n.tuesday, l10n.wednesday, l10n.thursday,
      l10n.friday, l10n.saturday, l10n.sunday,
    ];
    final months = [
      l10n.january, l10n.february, l10n.march, l10n.april, l10n.may, l10n.june,
      l10n.july, l10n.august, l10n.september, l10n.october, l10n.november, l10n.december,
    ];
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday, ${date.day} $month';
  }

  DateTime? _nextOccurrence(RoutineTaskModel task, DateTime now) {
    var dt = DateTime(now.year, now.month, now.day, task.hour, task.minute);
    if (!dt.isAfter(now)) {
      if (!task.repeatDaily) return null;
      dt = dt.add(const Duration(days: 1));
    }
    return dt;
  }

  (RoutineTaskModel, DateTime)? _findNextReminder() {
    final now = DateTime.now();
    RoutineTaskModel? bestTask;
    DateTime? bestTime;

    for (final task in _routineTasks.where((t) => t.notifyEnabled)) {
      final dt = _nextOccurrence(task, now);
      if (dt == null) continue;
      if (bestTime == null || dt.isBefore(bestTime)) {
        bestTime = dt;
        bestTask = task;
      }
    }

    return (bestTask != null && bestTime != null) ? (bestTask, bestTime) : null;
  }

  String _reminderTimeText(DateTime time, DateTime now, {required bool urdu}) {
    final isTomorrow = time.year != now.year || time.month != now.month || time.day != now.day;
    final formatted = TimeOfDay.fromDateTime(time).format(context);
    if (urdu) {
      return '${isTomorrow ? "کل" : "آج"} $formatted بجے';
    }
    return '${isTomorrow ? "Tomorrow" : "Today"} at $formatted';
  }

  Widget _reminderCard({
    required IconData icon,
    required String label,
    required String title,
    String? subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.primaryDark, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderBanner(AppLocalizations l10n, bool isUrdu) {
    final next = _findNextReminder();
    if (next == null) {
      return _reminderCard(
        icon: Icons.notifications_none_rounded,
        label: l10n.noReminders,
        title: l10n.haveNoUpcomingTasks,
      );
    }

    final (task, time) = next;
    return _reminderCard(
      icon: _categoryIcons[task.category] ?? Icons.task_alt_rounded,
      label: l10n.nextReminder,
      title: task.title,
      subtitle: _reminderTimeText(time, DateTime.now(), urdu: isUrdu),
    );
  }


  Future<void> _handleQuintupleTapCandidate() async {
    _tapCount++;
    _tapTimer?.cancel();
    _tapTimer = Timer(const Duration(milliseconds: 700), () => _tapCount = 0);

    if (_tapCount == 5) {
      _tapCount = 0;
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const SignInScreen()));
      await _refreshDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final now = DateTime.now();
    final patientName = _patientName ?? l10n.there;
    // _caregiverName is fetched for other screens/features; not shown here
    // directly, kept for parity with the original fields.

    return GestureDetector(
      onTap: _handleQuintupleTapCandidate,
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: Color.fromARGB(255, 255, 255, 255),
                          shape: BoxShape.circle,
                        ),
                        child: _timeIcon(now.hour),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          '${_greeting(l10n, now.hour)}${isUrdu ? "،" : ","} $patientName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formattedDate(l10n, now),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  _buildReminderBanner(l10n, isUrdu),

                  const SizedBox(height: 28),
                  Text(
                    l10n.whatWouldLikeDo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.05,
                    children: [
                      for (final t in _tiles)
                        BigActionTile(
                          icon: t.icon,
                          label: t.label(l10n),
                          color: t.color,
                          background: t.background,
                          onTap: () => _navigateAndRefresh(t.page()),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}