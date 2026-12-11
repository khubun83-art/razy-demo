import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../data/app_fonts.dart';
import '../data/avatar_image.dart';
import '../data/shop.dart';
import '../widgets/avatar_frame.dart';
import '../data/avatars.dart';
import '../data/courses.dart';
import '../main.dart';
import '../state/leaderboard.dart';
import '../data/lang.dart';
import '../state/raffle.dart';
import 'about_page.dart';
import 'redeem_page.dart';
import 'satisfaction_page.dart';
import '../state/progress.dart';
import '../state/bot_token.dart';
import '../state/community.dart';
import '../state/fingerprint.dart';
import '../state/token_vault.dart';
import 'dev_apply_page.dart';
import 'dev_portal_page.dart';
import 'token_page.dart';
import '../theme.dart';
import '../widgets/account_check.dart';
import '../widgets/smooth_page_route.dart';
import '../state/stats.dart';
import 'avatar_crop_page.dart';
import 'change_password_page.dart';
import 'onboarding_page.dart';
import 'survey_page.dart';
import '../state/reminders.dart' as reminders_state;
import 'leaderboard_page.dart';
import 'placement_page.dart';

/// Who is signed in, how far they got, and the settings.
Future<Uint8List?> _pickFromGallery() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1024,
  );
  return file?.readAsBytes();
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.pickImage = _pickFromGallery});

  /// Returns the bytes of a picture chosen on the device, or null.
  final Future<Uint8List?> Function() pickImage;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? get _user =>
      Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser : null;

  Future<void> _signOut() async {
    final progress = ProgressScope.read(context);
    final navigator = Navigator.of(context);
    if (Firebase.apps.isNotEmpty) await FirebaseAuth.instance.signOut();
    progress.signOut();
    botToken = '';
    unawaited(tokenVault.clear());
    unawaited(fingerprint.disable());
    navigator.pushAndRemoveUntil(
      // Firebase start-up has long finished by the time anyone signs out.
      SmoothPageRoute(WelcomePage(firebaseReady: Future<void>.value())),
      (route) => false,
    );
  }

  Future<void> _rename() async {
    final user = _user!;
    var name = user.displayName ?? '';
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'ชื่อที่แสดง', 'Display name')),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          maxLength: 30,
          onChanged: (value) => name = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr(context, 'ยกเลิก', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name.trim()),
            child: Text(tr(context, 'บันทึก', 'Save')),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    try {
      await user.updateDisplayName(result);
      if (mounted) setState(() {});
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'บันทึกชื่อไม่สำเร็จ (${error.code})',
              'Could not save the name (${error.code})',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _uploadPhoto(LearnerProgress progress) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    try {
      final raw = await widget.pickImage();
      if (raw == null) return;
      final image = await decodeAvatarSource(raw);
      if (!mounted) return;
      final crop = await Navigator.of(context).push<Rect>(
        MaterialPageRoute(builder: (_) => AvatarCropPage(image: image)),
      );
      if (crop == null) return;
      progress.setPhoto(await prepareAvatar(raw, crop: crop));
    } on AvatarImageException catch (error) {
      say(error.message);
    } catch (_) {
      if (mounted) {
        say(
          tr(
            context,
            'เปิดรูปไม่สำเร็จ ลองใหม่อีกครั้ง',
            'Could not open the picture',
          ),
        );
      }
    }
  }

  static String _clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  Future<void> _toggleReminder(LearnerProgress progress, bool on) async {
    if (!on) {
      progress.setReminder(on: false);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final denied = tr(
      context,
      'ไม่ได้รับอนุญาตแจ้งเตือน เปิดได้ที่ตั้งค่าเครื่อง → แอป → การแจ้งเตือน',
      'Notifications are blocked. Allow them in Settings, Apps, Notifications',
    );
    if (await reminders_state.reminders.requestPermission()) {
      progress.setReminder(on: true);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
    }
  }

  Future<void> _pickReminderTime(LearnerProgress progress) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: progress.reminderMinutes ~/ 60,
        minute: progress.reminderMinutes % 60,
      ),
    );
    if (picked != null) {
      progress.setReminder(minutes: picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _pickFont(LearnerProgress progress) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final f in appFonts)
              ListTile(
                key: ValueKey('font-${f.id}'),
                selected: f.id == progress.font,
                leading: Icon(
                  f.id == progress.font
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                ),
                title: Text(
                  tr(context, 'สร้างบอทดิสคอร์ด', 'Build a Discord bot'),
                  style: TextStyle(fontFamily: f.heading, fontSize: 18),
                ),
                subtitle: Text(f.name, style: TextStyle(fontFamily: f.body)),
                onTap: () => Navigator.pop(context, f.id),
              ),
          ],
        ),
      ),
    );
    if (id != null) progress.setFont(id);
  }

  Future<void> _pickAvatar(LearnerProgress progress) async {
    final googlePhoto = _user?.photoURL;
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr(context, 'เลือกรูปโปรไฟล์', 'Choose a picture'),
                style: TextStyle(fontSize: 17),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: Text(
                  tr(context, 'เลือกรูปจากเครื่อง', 'Pick from this phone'),
                ),
                subtitle: Text(
                  tr(
                    context,
                    'เห็นเฉพาะคุณ ไม่แสดงในอันดับ',
                    'Only you see it, not the ranking',
                  ),
                ),
                onTap: () => Navigator.of(context).pop('_gallery'),
              ),
              if (googlePhoto != null)
                ListTile(
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundImage: NetworkImage(googlePhoto),
                  ),
                  title: Text(
                    tr(
                      context,
                      'ใช้รูปจากบัญชี Google',
                      'Use your Google picture',
                    ),
                  ),
                  subtitle: Text(
                    tr(
                      context,
                      'เห็นเฉพาะคุณ ไม่แสดงในอันดับ',
                      'Only you see it, not the ranking',
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop('google'),
                ),
              const Divider(),
              Text(tr(context, 'หรือเลือกรูปสัตว์', 'Or pick an animal')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final a in avatars)
                    InkWell(
                      borderRadius: BorderRadius.circular(32),
                      onTap: () => Navigator.of(context).pop(a.id),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: a.id == progress.avatar
                            ? AppColors.accent
                            : context.colors.surfaceHigh,
                        child: Text(
                          a.emoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (id == '_gallery') {
      await _uploadPhoto(progress);
    } else if (id != null) {
      progress.setAvatar(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final user = _user;
    final name = user?.displayName?.isNotEmpty == true
        ? user!.displayName!
        : tr(context, 'ผู้เรียน', 'Learner');
    // Google and Facebook accounts have no password to change here.
    final hasPassword =
        user?.providerData.any((p) => p.providerId == 'password') ?? false;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _header(
          name,
          user?.email ?? tr(context, 'โหมดทดสอบ', 'Test mode'),
          progress,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _stat(Icons.bolt_rounded, AppColors.yellow, '${progress.xp}', 'XP'),
            _stat(
              Icons.local_fire_department_rounded,
              AppColors.orange,
              '${progress.streak}',
              tr(context, 'วันติด', 'Day streak'),
            ),
            _stat(
              Icons.check_circle_rounded,
              AppColors.green,
              '${progress.totalCompleted}',
              tr(context, 'บทที่จบ', 'Lessons done'),
            ),
          ],
        ),
        if (user != null) ...[
          const SizedBox(height: 18),
          _group([
            _setting(
              Icons.leaderboard_rounded,
              tr(context, 'อันดับผู้เรียน', 'Ranking'),
              () => Navigator.of(context).push(
                SmoothPageRoute(
                  LeaderboardPage(
                    myId: user.uid,
                    // Put this learner on the board before reading it.
                    load: () async {
                      await publishRank(
                        user.uid,
                        progress.xp,
                        rankAvatar(progress.avatar),
                      );
                      return topRanks();
                    },
                  ),
                ),
              ),
            ),
          ]),
        ],
        _title(tr(context, 'คอร์สของฉัน', 'My courses')),
        _group([
          for (final course in courses)
            ListTile(
              leading: Icon(course.icon, color: course.color),
              title: Text(course.name),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value:
                        progress.completedCount(course.id) /
                        course.lessons.length,
                    color: course.color,
                    backgroundColor: context.colors.surfaceHigh,
                  ),
                ),
              ),
              trailing: Text(
                '${progress.completedCount(course.id)}/${course.lessons.length}',
              ),
            ),
        ]),
        _title(tr(context, 'บัญชี', 'Account')),
        _group([
          if (user != null)
            _setting(
              Icons.redeem_rounded,
              tr(context, 'รับรางวัลด้วยโค้ด', 'Redeem a prize code'),
              () => Navigator.of(context).push(
                SmoothPageRoute(
                  RedeemPage(store: FirestoreRaffle(), uid: user.uid),
                ),
              ),
            ),
          if (user != null)
            _setting(
              Icons.rate_review_rounded,
              tr(context, 'แบบประเมินความพึงพอใจ', 'Satisfaction form'),
              () =>
                  Navigator.of(context)
                      .push(SmoothPageRoute(SatisfactionPage(uid: user.uid))),
            ),
          _setting(
            Icons.qr_code_rounded,
            tr(context, 'โหลดแอพและติดต่อ', 'Get the app and contact'),
            () =>
                Navigator.of(context).push(SmoothPageRoute(const AboutPage())),
          ),
          if (user != null)
            _setting(
              Icons.badge_rounded,
              tr(context, 'แก้ชื่อที่แสดง', 'Edit display name'),
              _rename,
            ),
          if (hasPassword)
            _setting(
              Icons.lock_reset_rounded,
              tr(context, 'เปลี่ยนรหัสผ่าน', 'Change password'),
              () =>
                  Navigator.of(context)
                      .push(SmoothPageRoute(const ChangePasswordPage())),
            ),
          _setting(
            Icons.logout_rounded,
            tr(context, 'ออกจากระบบ', 'Sign out'),
            _signOut,
          ),
        ]),
        _title(tr(context, 'การตั้งค่า', 'Settings')),
        _group([
          SwitchListTile(
            secondary: const Icon(Icons.leaderboard_rounded),
            title: Text(
              tr(context, 'แสดงชื่อฉันในอันดับ', 'Show my name in the ranking'),
            ),
            subtitle: Text(
              tr(
                context,
                'ปิดแล้วชื่อและ XP จะไม่ปรากฏให้คนอื่นเห็น',
                'Off hides your name and XP from others',
              ),
            ),
            value: progress.showInRanking,
            onChanged: progress.setShowInRanking,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_rounded),
            title: Text(tr(context, 'เสียงเอฟเฟกต์', 'Sound effects')),
            subtitle: Text(
              tr(
                context,
                'เสียงตอนตอบถูก ตอบผิด และจบบทเรียน',
                'Right, wrong and lesson-done sounds',
              ),
            ),
            value: progress.soundOn,
            onChanged: progress.setSound,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration_rounded),
            title: Text(
              tr(context, 'สั่นเมื่อตอบผิด', 'Vibrate on wrong answers'),
            ),
            subtitle: Text(
              tr(
                context,
                'จอสั่นและเครื่องสั่น (บางเครื่องปิดการสั่นไว้ในตั้งค่าระบบ)',
                'Screen and phone shake (some phones turn this off)',
              ),
            ),
            value: progress.vibrationOn,
            onChanged: progress.setVibration,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_rounded),
            title: Text(tr(context, 'เตือนให้เรียนทุกวัน', 'Daily reminder')),
            subtitle: Text(
              tr(
                context,
                'ถ้าวันนั้นเรียนแล้ว จะไม่เตือน',
                'Skipped on days you already studied',
              ),
            ),
            value: progress.reminderOn,
            onChanged: (on) => _toggleReminder(progress, on),
          ),
          if (progress.reminderOn)
            _setting(
              Icons.schedule_rounded,
              tr(
                context,
                'เวลา ${_clock(progress.reminderMinutes)}',
                'At ${_clock(progress.reminderMinutes)}',
              ),
              () => _pickReminderTime(progress),
            ),
          _setting(
            Icons.key_rounded,
            tr(context, 'Token ของบอท', 'Bot tokens'),
            () =>
                Navigator.of(context).push(SmoothPageRoute(const TokenPage())),
          ),
          _setting(
            Icons.smart_toy_rounded,
            tr(
              context,
              'วิธีสร้างบอทและเอา Token',
              'How to create a bot and get a token',
            ),
            () =>
                Navigator.of(context)
                    .push(SmoothPageRoute(const DevPortalPage())),
          ),
          if (user != null)
            _setting(
              Icons.sentiment_satisfied_rounded,
              tr(context, 'ให้คะแนนและส่งความเห็น', 'Rate and send feedback'),
              () => Navigator.of(context).push(
                SmoothPageRoute(
                  SurveyPage(
                    submit: (rating, kind, comment) =>
                        submitSurvey(user.uid, rating, kind, comment),
                  ),
                ),
              ),
            ),
          if (user != null)
            _setting(
              Icons.verified_user_rounded,
              tr(context, 'ตรวจสิทธิ์บัญชี', 'Check account rights'),
              () => showAccountCheck(context, user),
            ),
          if (user != null)
            _setting(
              Icons.code_rounded,
              tr(
                context,
                'สมัครเป็นนักพัฒนาเทมเพลต',
                'Apply as template developer',
              ),
              () => Navigator.of(context).push(
                SmoothPageRoute(
                  DevApplyPage(
                    store: FirestoreCommunity(),
                    uid: user.uid,
                    account: user.email ?? user.uid,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'th', label: Text('ไทย')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              showSelectedIcon: false,
              selected: {progress.language},
              onSelectionChanged: (v) => progress.setLanguage(v.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(tr(context, 'ตามเครื่อง', 'System')),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(tr(context, 'สว่าง', 'Light')),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(tr(context, 'มืด', 'Dark')),
                ),
              ],
              showSelectedIcon: false,
              selected: {progress.themeMode},
              onSelectionChanged: (v) => progress.setThemeMode(v.first),
            ),
          ),
          _setting(
            Icons.text_fields_rounded,
            tr(
              context,
              'รูปแบบตัวอักษร: ${appFontById(progress.font).name}',
              'Font: ${appFontById(progress.font).name}',
            ),
            () => _pickFont(progress),
          ),
          _setting(
            Icons.help_outline_rounded,
            tr(context, 'คำแนะนำการใช้งาน', 'How to use'),
            () {
              final navigator = Navigator.of(context);
              navigator.push(
                SmoothPageRoute(OnboardingPage(onDone: navigator.pop)),
              );
            },
          ),
          _setting(
            Icons.straighten_rounded,
            tr(context, 'วัดระดับใหม่', 'Retake placement test'),
            () {
              final navigator = Navigator.of(context);
              navigator.push(
                SmoothPageRoute(PlacementPage(onDone: navigator.pop)),
              );
            },
          ),
        ]),
        const SizedBox(height: 12),
        Text(
          user != null
              ? tr(
                  context,
                  'บันทึกความคืบหน้าไว้กับบัญชีของคุณ',
                  'Progress is saved to your account',
                )
              : tr(
                  context,
                  'โหมดเดโม: ความคืบหน้าจะหายเมื่อปิดแอปหรือออกจากระบบ',
                  'Demo mode: progress is lost when you close the app or sign out',
                ),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colors.muted, fontSize: 12),
        ),
      ],
    );
  }

  /// A device or Google picture, when that is what the learner chose.
  ImageProvider? _avatarImage(LearnerProgress progress) {
    final photo = progress.photo;
    if (progress.avatar == 'photo' && photo != null) return MemoryImage(photo);
    final google = _user?.photoURL;
    if (progress.avatar == 'google' && google != null) {
      return NetworkImage(google);
    }
    return null;
  }

  Widget _header(
    String name,
    String email,
    LearnerProgress progress,
  ) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: progress.equipped(ShopKind.card) == null
          ? AppColors.brand
          : LinearGradient(
              colors: progress.equipped(ShopKind.card)!.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: Row(
        children: [
          Tooltip(
            message: tr(context, 'เปลี่ยนรูปโปรไฟล์', 'Change picture'),
            child: GestureDetector(
              onTap: () => _pickAvatar(progress),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AvatarFrame(
                    frame: progress.equipped(ShopKind.frame),
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      foregroundImage: _avatarImage(progress),
                      child: Text(
                        avatarEmoji(progress.avatar) ??
                            name.characters.first.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 30,
                          color: AppColors.accentDark,
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    right: -2,
                    bottom: -2,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: AppColors.yellow,
                      child: Icon(
                        Icons.edit_rounded,
                        size: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 20)),
                Text(email, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Text(
                  tr(
                    context,
                    'เลเวล ${progress.level} · ${levelTitle(progress.level)}',
                    'Level ${progress.level}, ${levelTitle(progress.level)}',
                  ),
                ),
                LinearProgressIndicator(
                  value: progress.xpIntoLevel / LearnerProgress.xpPerLevel,
                  color: AppColors.yellow,
                  backgroundColor: Colors.black26,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _stat(IconData icon, Color color, String value, String label) =>
      Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: cardDecoration(context),
          child: Column(
            children: [
              Icon(icon, color: color),
              Text(value, style: const TextStyle(fontSize: 20)),
              Text(
                label,
                style: TextStyle(color: context.colors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
    child: Text(text, style: const TextStyle(fontSize: 17)),
  );

  Widget _group(List<Widget> children) =>
      Card(child: Column(children: children));

  Widget _setting(IconData icon, String label, VoidCallback onTap) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
