import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/app_fonts.dart';
import '../data/blocks.dart';
import '../data/courses.dart';
import '../data/shop.dart';

/// Where learner progress is kept. The demo uses [MemoryProgressStore];
/// a Firestore-backed store can replace it once Firebase is configured.
abstract class ProgressStore {
  Future<Map<String, dynamic>?> load();
  Future<void> save(Map<String, dynamic> data);
  Future<void> clear();
}

/// Keeps progress only while the app is running.
class MemoryProgressStore implements ProgressStore {
  Map<String, dynamic>? _data;

  @override
  Future<Map<String, dynamic>?> load() async => _data;

  @override
  Future<void> save(Map<String, dynamic> data) async => _data = data;

  @override
  Future<void> clear() async => _data = null;
}

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isUnlocked,
    this.hidden = false,
  });

  /// A secret badge shows as "???" until it is earned.
  final bool hidden;
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool Function(LearnerProgress p) isUnlocked;
}

final achievements = <Achievement>[
  Achievement(
    id: 'first-lesson',
    title: 'ก้าวแรก',
    description: 'เรียนจบบทเรียนแรก',
    icon: Icons.flag_rounded,
    color: const Color(0xFF19A765),
    isUnlocked: (p) => p.totalCompleted >= 1,
  ),
  Achievement(
    id: 'perfect',
    title: 'ไม่พลาดเลย',
    description: 'จบบทเรียนโดยไม่ตอบผิด',
    icon: Icons.verified_rounded,
    color: const Color(0xFF4657F5),
    isUnlocked: (p) => p.perfectLessons >= 1,
  ),
  Achievement(
    id: 'three-lessons',
    title: 'ขยันเรียน',
    description: 'เรียนจบ 3 บทเรียน',
    icon: Icons.local_library_rounded,
    color: const Color(0xFF8D36F2),
    isUnlocked: (p) => p.totalCompleted >= 3,
  ),
  Achievement(
    id: 'xp-100',
    title: 'นักสะสม XP',
    description: 'สะสมครบ 100 XP',
    icon: Icons.bolt_rounded,
    color: const Color(0xFFF59E0B),
    isUnlocked: (p) => p.xp >= 100,
  ),
  Achievement(
    id: 'streak-3',
    title: 'ไฟไม่มอด',
    description: 'เรียนต่อเนื่อง 3 วัน',
    icon: Icons.local_fire_department_rounded,
    color: const Color(0xFFEF6C00),
    isUnlocked: (p) => p.streak >= 3,
  ),
  Achievement(
    id: 'polyglot',
    title: 'สองภาษา',
    description: 'เรียนจบอย่างน้อย 1 บทในทุกภาษา',
    icon: Icons.translate_rounded,
    color: const Color(0xFF0EA5E9),
    isUnlocked: (p) => courses.every((c) => p.completedCount(c.id) >= 1),
  ),
  Achievement(
    id: 'course-done',
    title: 'ผู้สร้างบอท',
    description: 'เรียนจบครบหนึ่งคอร์ส',
    icon: Icons.smart_toy_rounded,
    color: const Color(0xFFDB2777),
    isUnlocked: (p) =>
        courses.any((c) => p.completedCount(c.id) == c.lessons.length),
  ),
  Achievement(
    id: 'night-owl',
    title: 'นกฮูกเที่ยงคืน',
    description: 'เรียนจบบทเรียนระหว่าง 00:00-04:59',
    icon: Icons.nightlight_round,
    color: const Color(0xFF3949AB),
    hidden: true,
    isUnlocked: (p) => p.studiedAtNight,
  ),
  Achievement(
    id: 'early-bird',
    title: 'นกตื่นเช้า',
    description: 'เรียนจบบทเรียนระหว่าง 05:00-06:59',
    icon: Icons.wb_twilight_rounded,
    color: const Color(0xFFFB8C00),
    hidden: true,
    isUnlocked: (p) => p.studiedInMorning,
  ),
  Achievement(
    id: 'perfect-5',
    title: 'ไร้ที่ติ',
    description: 'จบบทเรียนโดยไม่ตอบผิด 5 บท',
    icon: Icons.diamond_rounded,
    color: const Color(0xFF00ACC1),
    hidden: true,
    isUnlocked: (p) => p.perfectLessons >= 5,
  ),
];

class LessonResult {
  const LessonResult({
    required this.xpEarned,
    required this.streak,
    required this.newAchievements,
    this.goalBonus = 0,
    this.streakRewards = const [],
  });

  /// Extra XP for reaching the daily goal with this lesson.
  final int goalBonus;

  /// Streak milestones reached with this lesson: (days, XP).
  final List<(int, int)> streakRewards;
  final int xpEarned;
  final int streak;
  final List<Achievement> newAchievements;
}

/// The learner's XP, level, streak, hearts, and finished lessons.
class LearnerProgress extends ChangeNotifier {
  LearnerProgress({ProgressStore? store, DateTime Function()? clock})
    : _store = store ?? MemoryProgressStore(),
      _clock = clock ?? DateTime.now;

  static const maxHearts = 5;

  /// One heart comes back after this long.
  static const heartEvery = Duration(minutes: 30);

  /// XP that buys one heart. Level and ranking keep counting all XP earned.
  static const heartPrice = 20;
  static const xpPerLevel = 100;
  static const xpPerLesson = 10;
  static const perfectBonus = 5;
  static const dailyBonus = 10;
  static const goalChoices = [10, 20, 50];

  /// Days of studying in a row that pay a one-time reward, and the XP.
  static const streakMilestones = {3: 10, 7: 25, 14: 50, 30: 100};

  ProgressStore _store;
  final DateTime Function() _clock;

  int _xp = 0;
  int _hearts = maxHearts;

  /// When the heart now coming back started; null while full.
  DateTime? _heartsAt;
  int _spentXp = 0;
  int _streak = 0;
  int _perfectLessons = 0;
  DateTime? _lastStudyDay;
  String _courseId = courses.first.id;
  final Map<String, Set<String>> _completed = {};

  ThemeMode _themeMode = ThemeMode.system;
  String _font = 'mix';

  /// Id of the chosen look for the Thai text (see appFonts).
  String get font => _font;

  String _language = 'th';

  /// Chosen on this device before the account loaded; it wins over the save.
  String? _picked;

  /// Saves the pick on this phone, so a restart still shows it.
  void Function(String code)? rememberLanguage;

  /// `th` or `en`, for the app's own labels.
  String get language => _language;

  void setLanguage(String code) {
    final next = code == 'en' ? 'en' : 'th';
    _picked = next;
    rememberLanguage?.call(next);
    if (_language == next) return;
    _language = next;
    _changed();
  }

  void setFont(String id) {
    if (_font == id) return;
    _font = id;
    _changed();
  }

  ThemeMode get themeMode => _themeMode;

  /// Id of the chosen profile picture, or null for the initial letter.
  String? _avatar;
  String? get avatar => _avatar;

  int _dailyGoal = 20;
  int _xpTodayRaw = 0;
  String _xpDay = '';
  String _goalPaidDay = '';
  final Set<int> _paidStreaks = {};

  int get dailyGoal => _dailyGoal;
  bool isStreakPaid(int days) => _paidStreaks.contains(days);

  String get _todayKey {
    final t = _today();
    return '${t.year}-${t.month.toString().padLeft(2, '0')}-'
        '${t.day.toString().padLeft(2, '0')}';
  }

  /// XP earned today; starts again from 0 each day.
  int get xpToday => _xpDay == _todayKey ? _xpTodayRaw : 0;
  bool get goalReachedToday => xpToday >= _dailyGoal;

  void setDailyGoal(int xp) {
    if (!goalChoices.contains(xp) || xp == _dailyGoal) return;
    _dailyGoal = xp;
    _changed();
  }

  /// Adds XP, counting it for today. Returns the daily-goal bonus if this
  /// reached the goal for the first time today, otherwise 0.
  int _addXp(int amount) {
    _xp += amount;
    _coins += amount;
    final today = _todayKey;
    if (_xpDay != today) {
      _xpDay = today;
      _xpTodayRaw = 0;
    }
    _xpTodayRaw += amount;
    if (_xpTodayRaw >= _dailyGoal && _goalPaidDay != today) {
      _goalPaidDay = today;
      // The bonus is not counted toward the goal itself.
      _xp += dailyBonus;
      _coins += dailyBonus;
      return dailyBonus;
    }
    return 0;
  }

  bool _reminderOn = false;
  int _reminderMinutes = 19 * 60;

  bool get reminderOn => _reminderOn;

  /// Minutes after midnight for the daily reminder.
  int get reminderMinutes => _reminderMinutes;

  void setReminder({bool? on, int? minutes}) {
    final newMinutes = minutes == null
        ? _reminderMinutes
        : minutes.clamp(0, 1439);
    if ((on ?? _reminderOn) == _reminderOn && newMinutes == _reminderMinutes) {
      return;
    }
    _reminderOn = on ?? _reminderOn;
    _reminderMinutes = newMinutes;
    _changed();
  }

  int _coins = 0;
  final Set<String> _owned = {};
  final Map<String, String> _equipped = {};
  bool _night = false;
  bool _morning = false;

  /// Coins to spend in the shop: one for every XP earned, never taken away.
  int get coins => _coins;
  bool get studiedAtNight => _night;
  bool get studiedInMorning => _morning;

  bool owns(String id) => _owned.contains(id);

  ShopItem? equipped(ShopKind kind) => shopItem(_equipped[kind.name]);

  /// Pays for an event ticket. False when there are not enough coins.
  bool spendCoins(int amount) {
    if (amount < 0 || _coins < amount) return false;
    _coins -= amount;
    _changed();
    return true;
  }

  /// Wheel rounds whose XP was already given.
  final Set<int> _spinRounds = {};

  /// Every spin earns XP, once per round, win or not.
  void claimSpinXp(int round, int xp) {
    if (!_spinRounds.add(round)) return;
    _addXp(xp);
    _changed();
  }

  /// Gives a ticket's price back when entering failed.
  void refundCoins(int amount) {
    _coins += amount;
    _changed();
  }

  bool _welcomed = false;
  bool _acceptedTerms = false;
  bool get acceptedTerms => _acceptedTerms;

  /// Once per account: by default enough for one ticket.
  void claimWelcome([int bonus = 30]) {
    if (_welcomed) return;
    _welcomed = true;
    _xp += bonus;
    _coins += bonus;
    _changed();
  }

  void acceptTerms() {
    if (_acceptedTerms) return;
    _acceptedTerms = true;
    _changed();
  }

  /// Buys [item] if there are enough coins and it is not owned yet.
  bool buy(ShopItem item) {
    if (owns(item.id) || _coins < item.price) return false;
    _coins -= item.price;
    _owned.add(item.id);
    _equipped[item.kind.name] = item.id;
    _changed();
    return true;
  }

  void equip(ShopItem item) {
    if (!owns(item.id)) return;
    _equipped[item.kind.name] = item.id;
    _changed();
  }

  void unequip(ShopKind kind) {
    if (_equipped.remove(kind.name) != null) _changed();
  }

  bool _soundOn = true;
  bool _vibrationOn = true;
  bool get soundOn => _soundOn;

  /// Whether a wrong answer shakes the screen and buzzes the phone.
  bool get vibrationOn => _vibrationOn;

  void setSound(bool on) {
    if (_soundOn == on) return;
    _soundOn = on;
    _changed();
  }

  void setVibration(bool on) {
    if (_vibrationOn == on) return;
    _vibrationOn = on;
    _changed();
  }

  /// Whether the first-run tour has been seen.
  bool _onboarded = false;
  bool get onboarded => _onboarded;

  void setOnboarded() {
    if (_onboarded) return;
    _onboarded = true;
    _changed();
  }

  /// Saved block projects, by name, and the work in progress.
  final Map<String, List<dynamic>> _projects = {};
  List<dynamic>? _draft;
  static const maxProjects = 10;

  List<String> get projectNames => _projects.keys.toList();

  /// Saves under [name]. False when the name is empty or ten are already kept.
  bool saveProject(String name, List<TriggerBlock> blocks) {
    final key = name.trim();
    if (key.isEmpty) return false;
    if (!_projects.containsKey(key) && _projects.length >= maxProjects) {
      return false;
    }
    _projects[key] = blocksToJson(blocks);
    _changed();
    return true;
  }

  List<TriggerBlock>? loadProject(String name) =>
      _projects.containsKey(name) ? blocksFromJson(_projects[name]) : null;

  void deleteProject(String name) {
    if (_projects.remove(name) != null) _changed();
  }

  List<TriggerBlock>? get draft =>
      _draft == null ? null : blocksFromJson(_draft);

  void saveDraft(List<TriggerBlock> blocks) {
    _draft = blocksToJson(blocks);
    _changed();
  }

  /// Block-building stages the learner has passed.
  final Set<String> _challenges = {};
  static const challengeXp = 15;

  bool isChallengeDone(String id) => _challenges.contains(id);
  int get challengesDone => _challenges.length;

  /// Marks a stage passed and returns the XP earned: only the first time.
  int completeChallenge(String id) {
    if (!_challenges.add(id)) return 0;
    _addXp(challengeXp);
    _changed();
    return challengeXp;
  }

  /// Whether this learner's name and XP are shared in the ranking.
  bool _showInRanking = true;
  bool get showInRanking => _showInRanking;

  void setShowInRanking(bool value) {
    if (_showInRanking == value) return;
    _showInRanking = value;
    _changed();
  }

  /// A picture chosen from the device, kept as a small PNG.
  Uint8List? _photo;
  Uint8List? get photo => _photo;

  void setAvatar(String id) {
    if (_avatar == id) return;
    _avatar = id;
    _changed();
  }

  void setPhoto(Uint8List png) {
    _photo = png;
    _avatar = 'photo';
    _changed();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _changed();
  }

  /// Lessons whose document has been read.
  final Set<String> _read = {};

  /// Course id to the lesson index chosen by the placement check.
  final Map<String, int> _startAt = {};

  int get xp => _xp;
  bool get placed => _startAt.isNotEmpty;
  int startAt(String courseId) => _startAt[courseId] ?? 0;
  int get hearts => min(maxHearts, _hearts + _returned);

  int get _returned {
    final since = _heartsAt;
    if (since == null) return 0;
    final passed = _clock().difference(since);
    return passed.isNegative ? 0 : passed.inSeconds ~/ heartEvery.inSeconds;
  }

  /// Time left until the next heart; null while full.
  Duration? get nextHeartIn {
    final since = _heartsAt;
    if (since == null || hearts >= maxHearts) return null;
    return since.add(heartEvery * (_returned + 1)).difference(_clock());
  }

  int get spendableXp => max(0, _xp - _spentXp);

  /// Moves the hearts that have come back into the saved count.
  void _settle() {
    final back = _returned;
    _hearts = min(maxHearts, _hearts + back);
    _heartsAt = _hearts >= maxHearts ? null : _heartsAt?.add(heartEvery * back);
  }

  bool buyHeart() {
    _settle();
    if (_hearts >= maxHearts || spendableXp < heartPrice) return false;
    _spentXp += heartPrice;
    _hearts++;
    if (_hearts >= maxHearts) _heartsAt = null;
    _changed();
    return true;
  }

  int get perfectLessons => _perfectLessons;
  int get level => _xp ~/ xpPerLevel + 1;
  int get xpIntoLevel => _xp % xpPerLevel;
  Course get course => courseById(_courseId);

  /// Days in a row with at least one finished lesson. Drops to 0 when a day
  /// is missed.
  int get streak {
    final last = _lastStudyDay;
    if (last == null) return 0;
    return _today().difference(last).inDays > 1 ? 0 : _streak;
  }

  bool get studiedToday => _lastStudyDay == _today();

  int get totalCompleted =>
      _completed.values.fold(0, (sum, set) => sum + set.length);

  int completedCount(String courseId) => _completed[courseId]?.length ?? 0;

  bool isCompleted(String courseId, String lessonId) =>
      _completed[courseId]?.contains(lessonId) ?? false;

  /// Lessons up to the placement point are open without finishing the ones
  /// before them.
  bool isUnlocked(Course course, int index) =>
      index <= startAt(course.id) ||
      isCompleted(course.id, course.lessons[index - 1].id);

  /// Index of the first unfinished lesson from the placement point, then any
  /// skipped one, or -1 when all are finished.
  int nextLessonIndex(Course course) {
    bool open(Lesson lesson) => !isCompleted(course.id, lesson.id);
    final from = startAt(course.id);
    final next = from < course.lessons.length
        ? course.lessons.indexWhere(open, from)
        : -1;
    return next >= 0 ? next : course.lessons.indexWhere(open);
  }

  bool hasRead(String lessonId) => _read.contains(lessonId);

  void markRead(String lessonId) {
    if (_read.add(lessonId)) _changed();
  }

  void place(String courseId, int lessonIndex) {
    _courseId = courseId;
    _startAt[courseId] = lessonIndex;
    _changed();
  }

  List<Achievement> get unlockedAchievements =>
      achievements.where((a) => a.isUnlocked(this)).toList();

  DateTime _today() {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> load() async {
    final data = await _store.load();
    if (data != null) _applyJson(data);
    notifyListeners();
  }

  /// Switches to a signed-in learner's storage and loads it. If loading fails
  /// the old store stays, so saved progress is never overwritten with nothing.
  Future<void> useStore(ProgressStore store) async {
    final data = await store.load();
    _store = store;
    _clearMemory();
    if (data != null) _applyJson(data);
    notifyListeners();
    // Keep the pick in the account for next time.
    if (_picked != null && data != null && data['language'] != _picked) {
      _store.save(toJson());
    }
  }

  /// Forgets the learner on this device. Their saved progress is kept.
  void signOut() {
    _store = MemoryProgressStore();
    _clearMemory();
    _language = _picked ?? 'th';
    notifyListeners();
  }

  void selectCourse(String courseId) {
    if (_courseId == courseId) return;
    _courseId = courseId;
    _changed();
  }

  void loseHeart() {
    _settle();
    if (_hearts == 0) return;
    _hearts--;
    _heartsAt ??= _clock();
    _changed();
  }

  LessonResult completeLesson(
    Course course,
    Lesson lesson, {
    required int mistakes,
  }) {
    final before = unlockedAchievements.map((a) => a.id).toSet();
    final firstTime = !isCompleted(course.id, lesson.id);
    // Practising a finished lesson again still earns a little XP.
    var earned = firstTime ? xpPerLesson : xpPerLesson ~/ 2;
    if (mistakes == 0) {
      earned += perfectBonus;
      _perfectLessons++;
    }
    final bonus = _addXp(earned);
    _completed.putIfAbsent(course.id, () => {}).add(lesson.id);
    final hour = _clock().hour;
    if (hour < 5) _night = true;
    if (hour >= 5 && hour < 7) _morning = true;

    final today = _today();
    if (_lastStudyDay != today) {
      _streak = streak + 1;
      _lastStudyDay = today;
    }
    final rewards = <(int, int)>[];
    for (final m in streakMilestones.entries) {
      if (streak >= m.key && _paidStreaks.add(m.key)) {
        _xp += m.value;
        _coins += m.value;
        rewards.add((m.key, m.value));
      }
    }
    _changed();

    return LessonResult(
      goalBonus: bonus,
      streakRewards: rewards,
      xpEarned: earned,
      streak: streak,
      newAchievements: unlockedAchievements
          .where((a) => !before.contains(a.id))
          .toList(),
    );
  }

  Future<void> reset() async {
    _clearMemory();
    await _store.clear();
    notifyListeners();
  }

  void _clearMemory() {
    _xp = 0;
    _coins = 0;
    _owned.clear();
    _equipped.clear();
    _night = false;
    _morning = false;
    _hearts = maxHearts;
    _heartsAt = null;
    _spentXp = 0;
    _streak = 0;
    _perfectLessons = 0;
    _lastStudyDay = null;
    _courseId = courses.first.id;
    _completed.clear();
    _startAt.clear();
    _read.clear();
    _themeMode = ThemeMode.system;
    _font = 'mix';
    _language = 'th';
    _welcomed = false;
    _acceptedTerms = false;
    _avatar = null;
    _photo = null;
    _showInRanking = true;
    _challenges.clear();
    _projects.clear();
    _draft = null;
    _onboarded = false;
    _soundOn = true;
    _vibrationOn = true;
    _reminderOn = false;
    _reminderMinutes = 19 * 60;
    _dailyGoal = 20;
    _xpTodayRaw = 0;
    _xpDay = '';
    _goalPaidDay = '';
    _paidStreaks.clear();
    _spinRounds.clear();
  }

  void _changed() {
    notifyListeners();
    _store.save(toJson());
  }

  Map<String, dynamic> toJson() => {
    'xp': _xp,
    'coins': _coins,
    'owned': _owned.toList(),
    'equipped': Map<String, String>.of(_equipped),
    'night': _night,
    'morning': _morning,
    'hearts': _hearts,
    'heartsAt': _heartsAt?.toIso8601String(),
    'spentXp': _spentXp,
    'streak': _streak,
    'perfectLessons': _perfectLessons,
    'lastStudyDay': _lastStudyDay?.toIso8601String(),
    'courseId': _courseId,
    'startAt': Map<String, int>.of(_startAt),
    'read': _read.toList(),
    'theme': _themeMode.name,
    'font': _font,
    'language': _language,
    'welcomed': _welcomed,
    'terms': _acceptedTerms,
    'avatar': _avatar,
    'soundOn': _soundOn,
    'vibrationOn': _vibrationOn,
    'reminderOn': _reminderOn,
    'reminderMinutes': _reminderMinutes,
    'dailyGoal': _dailyGoal,
    'xpToday': _xpTodayRaw,
    'xpDay': _xpDay,
    'goalPaidDay': _goalPaidDay,
    'paidStreaks': _paidStreaks.toList(),
    'spinRounds': _spinRounds.toList(),
    'onboarded': _onboarded,
    // Copied: the store must not see this map cleared on sign-out.
    'projects': {for (final e in _projects.entries) e.key: e.value},
    if (_draft != null) 'draft': _draft,
    'challenges': _challenges.toList(),
    'showInRanking': _showInRanking,
    if (_photo != null) 'photo': base64Encode(_photo!),
    'completed': {
      for (final entry in _completed.entries) entry.key: entry.value.toList(),
    },
  };

  /// A saved value of the wrong type counts as missing, so one damaged field
  /// never stops the whole account from loading.
  static T? _as<T>(Object? value) => value is T ? value : null;

  void _applyJson(Map<String, dynamic> data) {
    _spinRounds
      ..clear()
      ..addAll(
        _as<List>(data['spinRounds'])?.whereType<num>().map((n) => n.toInt()) ??
            const [],
      );
    _xp = _as<num>(data['xp'])?.toInt() ?? 0;
    // Older saves had no coins: start them with as many as their XP.
    _coins = _as<num>(data['coins'])?.toInt() ?? _xp;
    _owned
      ..clear()
      ..addAll(_as<List>(data['owned'])?.whereType<String>() ?? const []);
    _equipped
      ..clear()
      ..addAll({
        for (final e in (_as<Map>(data['equipped']) ?? const {}).entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
      });
    _night = _as<bool>(data['night']) ?? false;
    _morning = _as<bool>(data['morning']) ?? false;
    _hearts = (_as<num>(data['hearts'])?.toInt() ?? maxHearts).clamp(
      0,
      maxHearts,
    );
    _heartsAt = DateTime.tryParse(_as<String>(data['heartsAt']) ?? '');
    // Saves from before hearts came back by time start counting now.
    if (_hearts < maxHearts) _heartsAt ??= _clock();
    _spentXp = _as<num>(data['spentXp'])?.toInt() ?? 0;
    _streak = _as<num>(data['streak'])?.toInt() ?? 0;
    _perfectLessons = _as<num>(data['perfectLessons'])?.toInt() ?? 0;
    final day = _as<String>(data['lastStudyDay']);
    _lastStudyDay = day == null ? null : DateTime.tryParse(day);
    _courseId = _as<String>(data['courseId']) ?? courses.first.id;
    _avatar = _as<String>(data['avatar']);
    _soundOn = _as<bool>(data['soundOn']) ?? true;
    _vibrationOn = _as<bool>(data['vibrationOn']) ?? true;
    _reminderOn = _as<bool>(data['reminderOn']) ?? false;
    _reminderMinutes = (_as<num>(data['reminderMinutes'])?.toInt() ?? 19 * 60)
        .clamp(0, 1439);
    _dailyGoal = goalChoices.contains(data['dailyGoal'])
        ? data['dailyGoal'] as int
        : 20;
    _xpTodayRaw = _as<num>(data['xpToday'])?.toInt() ?? 0;
    _xpDay = _as<String>(data['xpDay']) ?? '';
    _goalPaidDay = _as<String>(data['goalPaidDay']) ?? '';
    _paidStreaks
      ..clear()
      ..addAll([
        for (final d in _as<List>(data['paidStreaks']) ?? [])
          if (d is num) d.toInt(),
      ]);
    _onboarded = _as<bool>(data['onboarded']) ?? false;
    _projects.clear();
    final projects = data['projects'];
    if (projects is Map) {
      for (final e in projects.entries) {
        if (e.key is String && e.value is List) {
          _projects[e.key as String] = e.value as List;
        }
      }
    }
    _draft = data['draft'] is List ? data['draft'] as List : null;
    _challenges
      ..clear()
      ..addAll([
        for (final id in _as<List>(data['challenges']) ?? [])
          if (id is String) id,
      ]);
    _showInRanking = _as<bool>(data['showInRanking']) ?? true;
    final photo = data['photo'];
    _photo = null;
    if (photo is String) {
      try {
        _photo = base64Decode(photo);
      } on FormatException {
        // A damaged picture is dropped.
      }
    }
    _themeMode =
        ThemeMode.values.asNameMap()[data['theme']] ?? ThemeMode.system;
    _font = appFontById(_as<String>(data['font'])).id;
    // A save without it keeps what was picked on the first screen.
    final picked = _picked;
    if (picked != null) {
      _language = picked;
    } else if (data['language'] != null) {
      _language = data['language'] == 'en' ? 'en' : 'th';
    }
    _welcomed = data['welcomed'] == true;
    _acceptedTerms = data['terms'] == true;
    _startAt.clear();
    _read
      ..clear()
      ..addAll([
        for (final id in _as<List>(data['read']) ?? [])
          if (id is String) id,
      ]);
    final startAt = data['startAt'];
    if (startAt is Map) {
      for (final entry in startAt.entries) {
        final key = entry.key, value = entry.value;
        if (key is String && value is num) _startAt[key] = value.toInt();
      }
    }
    _completed.clear();
    final completed = data['completed'];
    if (completed is Map) {
      for (final entry in completed.entries) {
        final key = entry.key, ids = entry.value;
        if (key is! String || ids is! List) continue;
        _completed[key] = {
          for (final id in ids)
            if (id is String) id,
        };
      }
    }
  }
}

/// Makes [LearnerProgress] available to the widget tree.
class ProgressScope extends InheritedNotifier<LearnerProgress> {
  const ProgressScope({
    super.key,
    required LearnerProgress progress,
    required super.child,
  }) : super(notifier: progress);

  /// Reads without rebuilding on changes, for callbacks and timers.
  static LearnerProgress read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ProgressScope>()!.notifier!;

  static LearnerProgress of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProgressScope>()!.notifier!;
}
