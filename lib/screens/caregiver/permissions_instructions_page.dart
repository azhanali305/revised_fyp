import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fyp_revised/theme/app_theme.dart';
import 'package:fyp_revised/widgets/big_action_tile.dart';

/// Instructions page shown between caregiver registration and patient
/// creation. Tells the caregiver which phone permissions must be switched on
/// for every feature to work, and shows a live status for the two critical
/// ones (location "all the time" and notifications).
///
/// Navigation example (registration -> this page -> patient creation):
/// ```dart
/// Navigator.pushReplacement(context, MaterialPageRoute(
///   builder: (_) => PermissionsInstructionsPage(
///     onContinue: () => Navigator.pushReplacement(context,
///         MaterialPageRoute(builder: (_) => const YourPatientCreationPage())),
///   ),
/// ));
/// ```
class PermissionsInstructionsPage extends StatefulWidget {
  final VoidCallback onContinue;
  const PermissionsInstructionsPage({super.key, required this.onContinue});

  @override
  State<PermissionsInstructionsPage> createState() =>
      _PermissionsInstructionsPageState();
}

class _PermissionsInstructionsPageState
    extends State<PermissionsInstructionsPage> with WidgetsBindingObserver {
  bool _locationServiceOn = false;
  bool _locationAlways = false;
  bool _notificationsOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The caregiver leaves for Settings and comes back: re-check everything.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    bool serviceOn = false, always = false, notif = false;
    try {
      serviceOn = await Geolocator.isLocationServiceEnabled();
      always = (await Geolocator.checkPermission()) == LocationPermission.always;
    } catch (_) {}
    try {
      notif = await FlutterLocalNotificationsPlugin()
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.areNotificationsEnabled() ??
          false;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _locationServiceOn = serviceOn;
      _locationAlways = always;
      _notificationsOn = notif;
    });
  }

  /// Shows the system pop-ups. Android only grants "While using the app"
  /// from the pop-up; "Allow all the time" must be chosen in Settings.
  Future<void> _requestPermissions() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
    } catch (_) {}
    try {
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
    await _refresh();
  }

  // This page is shown before the patient exists, so the patient's language
  // is not known yet. The caregiver picks the language here; until they do,
  // it follows the app locale. The choice only affects this page.
  bool? _urduOverride;

  bool get _isUrdu =>
      _urduOverride ?? Localizations.localeOf(context).languageCode == 'ur';
  String _t(String en, String ur) => _isUrdu ? ur : en;

  Widget _languageToggle() {
    return Align(
      alignment: Alignment.centerRight, // physical right, even in RTL
      child: OutlinedButton.icon(
        onPressed: () => setState(() => _urduOverride = !_isUrdu),
        icon: const Icon(Icons.translate_rounded, size: 18),
        label: Text(_isUrdu ? 'English' : 'اردو'),
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  Widget _statusRow(String label, bool ok) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: ok ? Colors.green : AppColors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }

  Widget _section(IconData icon, String title, List<String> lines,
      {bool critical = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppListCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    color: critical ? AppColors.danger : AppColors.caregiver),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(l,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allCriticalOk =
        _locationServiceOn && _locationAlways && _notificationsOn;

    return Directionality(
      textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
      appBar: SimpleTopBar(title: _t('Before you continue', 'آگے بڑھنے سے پہلے')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _languageToggle(),
            const SizedBox(height: 8),
            Text(
              _t(
                'This app protects the patient even when it is closed, so '
                'it needs a few permissions. Please set them up on the '
                "PATIENT'S phone now. If any of them is off, safe-zone "
                'alerts, guidance and reminders will not work.',
                'یہ ایپ بند ہونے کی صورت میں بھی مریض کی حفاظت کرتی ہے، اس لیے '
                'اسے چند اجازتیں درکار ہیں۔ براہِ کرم یہ ابھی مریض کے فون پر '
                'آن کریں۔ اگر کوئی بھی بند ہوئی تو سیف زون الرٹس، رہنمائی اور '
                'یاد دہانیاں کام نہیں کریں گی۔',
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),

            // Live status of the two critical permissions.
            AppListCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_t('Current status', 'موجودہ حالت'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  _statusRow(_t('Location (GPS) is switched on', 'لوکیشن (GPS) آن ہے'),
                      _locationServiceOn),
                  _statusRow(
                      _t('Location access: "Allow all the time"',
                          'لوکیشن کی اجازت: "ہر وقت اجازت دیں"'),
                      _locationAlways),
                  _statusRow(_t('Notifications are allowed', 'نوٹیفکیشن کی اجازت ہے'),
                      _notificationsOn),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // BigPrimaryButton(
            //   label: _t('Allow location & notifications', 'لوکیشن اور نوٹیفکیشن کی اجازت دیں'),
            //   icon: Icons.verified_user_rounded,
            //   color: AppColors.caregiver,
            //   onTap: _requestPermissions,
            // ),
            // const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Geolocator.openAppSettings(),
              icon: const Icon(Icons.settings_rounded),
              label: Text(_t('Open app settings', 'ایپ کی سیٹنگز کھولیں'),
                  maxLines: 2),
            ),
            if (!_locationServiceOn) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Geolocator.openLocationSettings(),
                icon: const Icon(Icons.location_on_rounded),
                label: Text(_t('Turn on phone location', 'فون کی لوکیشن آن کریں'),
                    maxLines: 2),
              ),
            ],
            const SizedBox(height: 22),

            _section(
              Icons.location_on_rounded,
              _t('1. Location: "Allow all the time" (required)',
                  '1۔ لوکیشن: "ہر وقت اجازت دیں" (ضروری)'),
              [
                _t('Open Settings > Apps > Calm Mind > Permissions > Location.',
                    'سیٹنگز > ایپس > Calm Mind > اجازتیں > لوکیشن کھولیں۔'),
                _t('Choose "Allow all the time". "Only while using the app" is NOT enough, because safe-zone alerts must work when the app is closed.',
                    '"ہر وقت اجازت دیں" منتخب کریں۔ "صرف ایپ استعمال کے دوران" کافی نہیں، کیونکہ ایپ بند ہونے پر بھی سیف زون الرٹس چلنے چاہئیں۔'),
                _t('Switch on "Use precise location".',
                    '"درست لوکیشن استعمال کریں" آن کریں۔'),
                _t('Keep the phone\'s Location (GPS) switched on at all times. Do not turn it off in the quick settings.',
                    'فون کی لوکیشن (GPS) ہر وقت آن رکھیں۔ کوئیک سیٹنگز میں اسے بند نہ کریں۔'),
              ],
              critical: true,
            ),
            _section(
              Icons.notifications_active_rounded,
              _t('2. Notifications: allow (required)',
                  '2۔ نوٹیفکیشنز: اجازت دیں (ضروری)'),
              [
                _t('Open Settings > Apps > Calm Mind > Notifications and switch them ON for all categories.',
                    'سیٹنگز > ایپس > Calm Mind > نوٹیفکیشنز کھولیں اور تمام اقسام آن کریں۔'),
                _t('Do not put the phone on Do Not Disturb permanently, and do not silence this app.',
                    'فون کو مستقل "ڈسٹرب نہ کریں" پر نہ رکھیں اور اس ایپ کو خاموش نہ کریں۔'),
                _t('On Android 14 or newer, also allow "Full-screen notifications" for this app so the guidance screen can open by itself when the patient leaves the safe zone.',
                    'اینڈرائیڈ 14 یا نئے ورژن پر اس ایپ کے لیے "فل اسکرین نوٹیفکیشنز" کی اجازت بھی دیں تاکہ مریض کے سیف زون سے نکلنے پر رہنمائی کی اسکرین خود کھل سکے۔'),
              ],
              critical: true,
            ),
            _section(
              Icons.alarm_rounded,
              _t('3. Alarms & reminders',
                  '3۔ الارمز اور یاد دہانیاں'),
              [
                _t('Open Settings > Apps > Calm Mind > Alarms & reminders (or "Special app access") and allow it, so routine reminders ring on time.',
                    'سیٹنگز > ایپس > Calm Mind > الارمز اور یاد دہانیاں (یا "خصوصی ایپ رسائی") میں اجازت دیں تاکہ روٹین کی یاد دہانیاں بروقت بجیں۔'),
              ],
            ),
            _section(
              Icons.battery_charging_full_rounded,
              _t('4. Battery: do not restrict this app',
                  '4۔ بیٹری: اس ایپ کو محدود نہ کریں'),
              [
                _t('Open Settings > Apps > Calm Mind > Battery and choose "Unrestricted" (or "No restrictions").',
                    'سیٹنگز > ایپس > Calm Mind > بیٹری کھولیں اور "Unrestricted" (یا "کوئی پابندی نہیں") منتخب کریں۔'),
                _t('Turn off battery saver / power saving mode, or exclude this app from it.',
                    'بیٹری سیور / پاور سیونگ موڈ بند کریں یا اس ایپ کو اس سے مستثنیٰ کریں۔'),
                _t('On Xiaomi, Oppo, Vivo, Huawei, Samsung and similar phones, also allow "Autostart" / "Run in background" and lock the app in the recent-apps list.',
                    'شیاؤمی، اوپو، ویوو، ہواوے، سام سنگ اور اسی طرح کے فونز پر "آٹو اسٹارٹ" / "پس منظر میں چلنے" کی اجازت دیں اور ایپ کو ریسنٹ ایپس میں لاک کریں۔'),
              ],
            ),
            _section(
              Icons.camera_alt_rounded,
              _t('5. Camera, microphone and photos',
                  '5۔ کیمرہ، مائیکروفون اور تصاویر'),
              [
                _t('Camera: needed for the "Who is this?" face recognition feature.',
                    'کیمرہ: "یہ کون ہے؟" چہرہ پہچاننے کی سہولت کے لیے ضروری ہے۔'),
                _t('Microphone: needed to record voice messages and memories.',
                    'مائیکروفون: آواز کے پیغامات اور یادیں ریکارڈ کرنے کے لیے ضروری ہے۔'),
                _t('Photos / files: needed to add memory pictures and calming audio or video.',
                    'تصاویر / فائلیں: یادوں کی تصاویر اور پرسکون آڈیو یا ویڈیو شامل کرنے کے لیے ضروری ہے۔'),
                _t('Allow each of these when the app asks, or in Settings > Apps > Calm Mind > Permissions.',
                    'جب ایپ پوچھے تو ہر ایک کی اجازت دیں، یا سیٹنگز > ایپس > Calm Mind > اجازتیں میں دیں۔'),
              ],
            ),
            _section(
              Icons.wifi_off_rounded,
              _t('6. Good to know', '6۔ جاننے کی باتیں'),
              [
                _t('Safe-zone alerts and guidance back to the return point work without internet. Keep GPS on.',
                    'سیف زون الرٹس اور واپسی کے مقام تک رہنمائی انٹرنیٹ کے بغیر چلتی ہے۔ GPS آن رکھیں۔'),
                _t('Charge the patient\'s phone every day.',
                    'مریض کے فون کو روزانہ چارج کریں۔'),
                _t('If a permission is ever switched off later, the features that need it stop working until it is turned back on.',
                    'اگر بعد میں کوئی اجازت بند ہو جائے تو اس پر انحصار کرنے والی سہولتیں دوبارہ آن ہونے تک کام نہیں کریں گی۔'),
              ],
            ),

            const SizedBox(height: 6),
            if (!allCriticalOk)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _t(
                    'Some required permissions above are still off. You can continue, but safe-zone alerts will not work until they are on.',
                    'اوپر کی کچھ ضروری اجازتیں ابھی بند ہیں۔ آپ آگے بڑھ سکتے ہیں، لیکن جب تک یہ آن نہ ہوں سیف زون الرٹس کام نہیں کریں گے۔',
                  ),
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            BigPrimaryButton(
              label: _t('Continue',
                  'آگے بڑھیں'),
              icon: Icons.arrow_forward_rounded,
              color: AppColors.caregiver,
              onTap: widget.onContinue,
            ),
          ],
        ),
      ),
      ),
    );
  }
}