import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'artwork_download_stub.dart'
    if (dart.library.js_interop) 'artwork_download_web.dart'
    as artwork_download;

void main() {
  runApp(const HobbyHuntApp());
}

Widget _withCtrlSSave({required Widget child, required VoidCallback onSave}) {
  return CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.keyS, control: true): onSave,
    },
    child: Focus(autofocus: true, child: child),
  );
}

class DailyDrawingTheme {
  const DailyDrawingTheme(this.name, this.prompt, this.palette);

  final String name;
  final String prompt;
  final List<DrawingColor> palette;
}

class DailyMakeupLook {
  const DailyMakeupLook(this.name, this.colors);

  final String name;
  final Map<MakeupProduct, Color> colors;
}

class DailyChallenge {
  const DailyChallenge({
    required this.dateKey,
    required this.drawing,
    required this.mandala,
    required this.makeup,
  });

  final String dateKey;
  final DailyDrawingTheme drawing;
  final MandalaDesign mandala;
  final DailyMakeupLook makeup;

  static final _epoch = DateTime(2026, 12, 29);

  static const drawingThemes = <DailyDrawingTheme>[
    DailyDrawingTheme('Violet Sketchbook', 'Draw a cozy starry night sky.', [
      DrawingColor('Violet', Color(0xFF7850B4)),
      DrawingColor('Coral', Color(0xFFE97867)),
      DrawingColor('Blue', Color(0xFF4A83C5)),
      DrawingColor('Green', Color(0xFF4D9A78)),
      DrawingColor('Sunshine', Color(0xFFE5AF3B)),
      DrawingColor('Ink', Color(0xFF34303A)),
    ]),
    DailyDrawingTheme('Sunny Garden', 'Sketch your favorite flowers in bloom.', [
      DrawingColor('Marigold', Color(0xFFE8A33D)),
      DrawingColor('Leaf', Color(0xFF4F9D69)),
      DrawingColor('Petal', Color(0xFFE27A9B)),
      DrawingColor('Sky', Color(0xFF6DB6E0)),
      DrawingColor('Sand', Color(0xFFD9B98C)),
      DrawingColor('Bark', Color(0xFF6B4E3D)),
    ]),
    DailyDrawingTheme('Ocean Breeze', 'Imagine a calm day by the sea.', [
      DrawingColor('Lagoon', Color(0xFF2FA4B8)),
      DrawingColor('Foam', Color(0xFFDDEFF2)),
      DrawingColor('Navy', Color(0xFF2C4B7A)),
      DrawingColor('Seafoam', Color(0xFF88C9B8)),
      DrawingColor('Shell', Color(0xFFF0C7B5)),
      DrawingColor('Pebble', Color(0xFF6E7885)),
    ]),
    DailyDrawingTheme('Cozy Autumn', 'Draw a warm afternoon in the park.', [
      DrawingColor('Amber', Color(0xFFE39B3A)),
      DrawingColor('Rust', Color(0xFFC65B3C)),
      DrawingColor('Olive', Color(0xFF7B8C4B)),
      DrawingColor('Cream', Color(0xFFF1E4C8)),
      DrawingColor('Chestnut', Color(0xFF8B5A3C)),
      DrawingColor('Berry', Color(0xFF9E3B62)),
    ]),
    DailyDrawingTheme('Candy Pastels', 'Create something sweet and playful.', [
      DrawingColor('Mint', Color(0xFF8CD9BE)),
      DrawingColor('Lilac', Color(0xFFB8A0E0)),
      DrawingColor('Blush', Color(0xFFF0AEBE)),
      DrawingColor('Butter', Color(0xFFF5DA87)),
      DrawingColor('SkyBlue', Color(0xFFA3CFF2)),
      DrawingColor('Cocoa', Color(0xFF8A6559)),
    ]),
    DailyDrawingTheme('Night Lights', 'Paint a glowing city or fireworks.', [
      DrawingColor('Midnight', Color(0xFF2A2850)),
      DrawingColor('NeonPink', Color(0xFFF25C9B)),
      DrawingColor('Starlight', Color(0xFFF7E38C)),
      DrawingColor('Aurora', Color(0xFF55D6B5)),
      DrawingColor('Moon', Color(0xFFF4F1E6)),
      DrawingColor('Charcoal', Color(0xFF3D3A46)),
    ]),
    DailyDrawingTheme('Forest Trail', 'Sketch trees, leaves, and little trails.', [
      DrawingColor('Pine', Color(0xFF2E6A55)),
      DrawingColor('Moss', Color(0xFF7FA35A)),
      DrawingColor('Fern', Color(0xFF4D9A78)),
      DrawingColor('Sunbeam', Color(0xFFEBC76A)),
      DrawingColor('Clay', Color(0xFFB67152)),
      DrawingColor('Slate', Color(0xFF5C6670)),
    ]),
  ];

  static const mandalaDesigns = <MandalaDesign>[
    MandalaDesign('Lotus', [8, 12, 16]),
    MandalaDesign('Daisy', [6, 10, 14]),
    MandalaDesign('Starburst', [10, 14, 20]),
    MandalaDesign('Sun Wheel', [12, 16, 24]),
    MandalaDesign('Crystal Bloom', [7, 11, 15]),
    MandalaDesign('Butterfly Wings', [6, 12, 18]),
    MandalaDesign('Moon Spiral', [9, 15, 21]),
  ];

  static const makeupLooks = <DailyMakeupLook>[
    DailyMakeupLook('Soft Rose', {
      MakeupProduct.lipstick: Color(0xFFD66C83),
      MakeupProduct.eyeshadow: Color(0xFF9A83C7),
      MakeupProduct.blush: Color(0xFFE9A18B),
    }),
    DailyMakeupLook('Sunset Glow', {
      MakeupProduct.lipstick: Color(0xFFE78369),
      MakeupProduct.eyeshadow: Color(0xFFD9A842),
      MakeupProduct.blush: Color(0xFFE9A18B),
    }),
    DailyMakeupLook('Berry Bold', {
      MakeupProduct.lipstick: Color(0xFFB63F68),
      MakeupProduct.eyeshadow: Color(0xFF895A9C),
      MakeupProduct.blush: Color(0xFFD66C83),
    }),
    DailyMakeupLook('Golden Hour', {
      MakeupProduct.lipstick: Color(0xFFE9A18B),
      MakeupProduct.eyeshadow: Color(0xFFD9A842),
      MakeupProduct.blush: Color(0xFFE78369),
    }),
    DailyMakeupLook('Lavender Dream', {
      MakeupProduct.lipstick: Color(0xFF895A9C),
      MakeupProduct.eyeshadow: Color(0xFF9A83C7),
      MakeupProduct.blush: Color(0xFFD66C83),
    }),
    DailyMakeupLook('Cocoa Chic', {
      MakeupProduct.lipstick: Color(0xFF8A6559),
      MakeupProduct.eyeshadow: Color(0xFFD9A842),
      MakeupProduct.blush: Color(0xFFE9A18B),
    }),
    DailyMakeupLook('Coral Crush', {
      MakeupProduct.lipstick: Color(0xFFE78369),
      MakeupProduct.eyeshadow: Color(0xFFB63F68),
      MakeupProduct.blush: Color(0xFFE9A18B),
    }),
  ];

  static int _wrap(int value, int length) => ((value % length) + length) % length;

  static String dateKeyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DailyChallenge forDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final epoch = DateTime(_epoch.year, _epoch.month, _epoch.day);
    final index = day.difference(epoch).inDays;
    return DailyChallenge(
      dateKey: dateKeyFor(date),
      drawing: drawingThemes[_wrap(index, drawingThemes.length)],
      mandala: mandalaDesigns[_wrap(index, mandalaDesigns.length)],
      makeup: makeupLooks[_wrap(index, makeupLooks.length)],
    );
  }

  static DailyChallenge today() => forDate(DateTime.now());
}

class DailyChallengeBanner extends StatelessWidget {
  const DailyChallengeBanner({
    required this.label,
    required this.detail,
    super.key,
  });

  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('daily-challenge-banner'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_rounded,
              size: 18, color: colorScheme.onPrimaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimaryContainer,
                      ),
                ),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const teacherSteps = <String>[
  'Open a hobby: Drawing, Mandala Art, or Makeup Artist.',
  'Start a new activity with the "Start new" button.',
  'Create your artwork using the tools on screen.',
  'Save it with the Save button (or Ctrl+S).',
  'Complete the short quiz to finish the activity.',
];

class TeacherWelcomeDialog extends StatelessWidget {
  const TeacherWelcomeDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.school_rounded),
      title: const Text('Welcome, Teacher!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your work stays separate in your own profile.'),
          const SizedBox(height: 12),
          for (var i = 0; i < teacherSteps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('${i + 1}. ${teacherSteps[i]}'),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Start trying'),
        ),
      ],
    );
  }
}

class HobbyHuntApp extends StatelessWidget {
  const HobbyHuntApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF8A5CC2);

    return MaterialApp(
      title: 'HobbyHunt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          surface: const Color(0xFFFFFBFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFBFF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFBFF),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const HobbyHomePage(),
    );
  }
}

class UserProfile {
  const UserProfile({required this.id, required this.name});

  final String id;
  final String name;

  String toJson() => jsonEncode({'id': id, 'name': name});

  factory UserProfile.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return UserProfile(id: data['id'] as String, name: data['name'] as String);
  }
}

class ProfileSession {
  const ProfileSession({required this.profiles, required this.activeProfile});

  final List<UserProfile> profiles;
  final UserProfile activeProfile;
}

class ProfileStore {
  const ProfileStore._();

  static const defaultProfileId = 'profile-default';
  static const defaultProfile = UserProfile(id: defaultProfileId, name: 'Me');
  static const _profilesKey = 'hobby_hunt.profiles';
  static const _activeProfileKey = 'hobby_hunt.active_profile';

  static Future<ProfileSession> loadSession() async {
    final preferences = await SharedPreferences.getInstance();
    final storedProfiles =
        preferences.getStringList(_profilesKey) ?? const <String>[];
    var profiles = storedProfiles.map(UserProfile.fromJson).toList();

    if (profiles.isEmpty) {
      profiles = [defaultProfile];
      final saved = await preferences.setStringList(
        _profilesKey,
        profiles.map((profile) => profile.toJson()).toList(),
      );
      if (!saved) throw Exception('Could not initialize local profiles.');
    }

    final activeId = preferences.getString(_activeProfileKey);
    final activeProfile = profiles.firstWhere(
      (profile) => profile.id == activeId,
      orElse: () => profiles.first,
    );
    if (activeProfile.id != activeId) {
      final saved = await preferences.setString(
        _activeProfileKey,
        activeProfile.id,
      );
      if (!saved) throw Exception('Could not restore the active profile.');
    }

    return ProfileSession(
      profiles: List<UserProfile>.unmodifiable(profiles),
      activeProfile: activeProfile,
    );
  }

  static Future<ProfileSession> select(String profileId) async {
    final session = await loadSession();
    final matches = session.profiles.where(
      (profile) => profile.id == profileId,
    );
    if (matches.isEmpty) {
      throw FormatException('The selected profile no longer exists.');
    }

    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_activeProfileKey, profileId);
    if (!saved) throw Exception('Could not change the active profile.');
    return ProfileSession(
      profiles: session.profiles,
      activeProfile: matches.first,
    );
  }

  static Future<ProfileSession> create(String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const FormatException('Enter a profile name.');
    }

    final session = await loadSession();
    if (session.profiles.any(
      (profile) => profile.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      throw FormatException('A profile named "$cleanName" already exists.');
    }

    final profile = UserProfile(
      id: 'profile-${DateTime.now().microsecondsSinceEpoch}-${session.profiles.length}',
      name: cleanName,
    );
    final profiles = [...session.profiles, profile];
    final preferences = await SharedPreferences.getInstance();
    final profilesSaved = await preferences.setStringList(
      _profilesKey,
      profiles.map((entry) => entry.toJson()).toList(),
    );
    if (!profilesSaved) throw Exception('Could not save the new profile.');

    final activeSaved = await preferences.setString(
      _activeProfileKey,
      profile.id,
    );
    if (!activeSaved) throw Exception('Could not switch to the new profile.');
    return ProfileSession(
      profiles: List<UserProfile>.unmodifiable(profiles),
      activeProfile: profile,
    );
  }

  static Future<ProfileSession> ensureTeacher() async {
    final session = await loadSession();
    final existing = session.profiles.firstWhere(
      (profile) => profile.name.toLowerCase() == 'teacher',
      orElse: () => const UserProfile(id: '', name: ''),
    );
    if (existing.id.isNotEmpty) return select(existing.id);
    return create('Teacher');
  }

  static Future<ProfileSession> ensureStudent() async {
    final session = await loadSession();
    final existing = session.profiles.firstWhere(
      (profile) => profile.name.toLowerCase() == 'me',
      orElse: () => defaultProfile,
    );
    return select(existing.id);
  }
}

enum HobbyMood {
  happy('Happy'),
  calm('Calm'),
  normal('Normal'),
  bored('Bored'),
  tired('Tired');

  const HobbyMood(this.label);

  final String label;
}

class MoodCheckInAnswer {
  const MoodCheckInAnswer(this.mood);

  final HobbyMood? mood;
}

class MoodSession {
  const MoodSession({
    required this.id,
    required this.profileId,
    required this.activity,
    required this.startedAt,
    required this.beforeMood,
    this.endedAt,
    this.afterMood,
  });

  final String id;
  final String profileId;
  final String activity;
  final DateTime startedAt;
  final HobbyMood? beforeMood;
  final DateTime? endedAt;
  final HobbyMood? afterMood;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'activity': activity,
    'startedAt': startedAt.toIso8601String(),
    'beforeMood': beforeMood?.name,
    'endedAt': endedAt?.toIso8601String(),
    'afterMood': afterMood?.name,
  });

  factory MoodSession.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    final beforeMoodName = data['beforeMood'] as String?;
    final afterMoodName = data['afterMood'] as String?;
    return MoodSession(
      id: data['id'] as String,
      profileId: data['profileId'] as String,
      activity: data['activity'] as String,
      startedAt: DateTime.parse(data['startedAt'] as String),
      beforeMood: beforeMoodName == null
          ? null
          : HobbyMood.values.byName(beforeMoodName),
      endedAt: data['endedAt'] == null
          ? null
          : DateTime.parse(data['endedAt'] as String),
      afterMood: afterMoodName == null
          ? null
          : HobbyMood.values.byName(afterMoodName),
    );
  }
}

class MoodTrackerStore {
  const MoodTrackerStore._();

  static const storageKey = 'hobby_hunt.mood_sessions';

  static Future<MoodSession> start({
    required String profileId,
    required String activity,
    required HobbyMood? beforeMood,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final startedAt = DateTime.now();
    final session = MoodSession(
      id: '${startedAt.microsecondsSinceEpoch}-${records.length}',
      profileId: profileId,
      activity: activity,
      startedAt: startedAt,
      beforeMood: beforeMood,
    );
    records.add(session.toJson());
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) throw Exception('Local storage did not confirm the mood log.');
    return session;
  }

  static Future<MoodSession> complete({
    required String profileId,
    required String sessionId,
    required HobbyMood? afterMood,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final index = records.indexWhere((encoded) {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      return data['id'] == sessionId && data['profileId'] == profileId;
    });
    if (index < 0) throw StateError('The mood session could not be found.');

    final session = MoodSession.fromJson(records[index]);
    final completed = MoodSession(
      id: session.id,
      profileId: session.profileId,
      activity: session.activity,
      startedAt: session.startedAt,
      beforeMood: session.beforeMood,
      endedAt: DateTime.now(),
      afterMood: afterMood,
    );
    records[index] = completed.toJson();
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) throw Exception('Local storage did not confirm the mood log.');
    return completed;
  }

  static Future<List<MoodSession>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(MoodSession.fromJson)
        .where((session) => session.profileId == profileId)
        .toList();
  }
}

class MoodCheckInDialog extends StatefulWidget {
  const MoodCheckInDialog({
    required this.activity,
    required this.phase,
    super.key,
  });

  final String activity;
  final String phase;

  @override
  State<MoodCheckInDialog> createState() => _MoodCheckInDialogState();
}

class _MoodCheckInDialogState extends State<MoodCheckInDialog> {
  HobbyMood? _selectedMood;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.phase} ${widget.activity.toLowerCase()}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How are you feeling right now?'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final mood in HobbyMood.values)
                ChoiceChip(
                  label: Text(mood.label),
                  selected: _selectedMood == mood,
                  onSelected: (_) => setState(() => _selectedMood = mood),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, const MoodCheckInAnswer(null)),
          child: const Text('Skip mood'),
        ),
        FilledButton(
          onPressed: _selectedMood == null
              ? null
              : () => Navigator.pop(
                  context,
                  MoodCheckInAnswer(_selectedMood),
                ),
          child: Text(widget.phase == 'Before' ? 'Start activity' : 'Finish'),
        ),
      ],
    );
  }
}

Future<MoodSession?> _startMoodSession(
  BuildContext context, {
  required UserProfile profile,
  required String activity,
}) async {
  final answer = await showDialog<MoodCheckInAnswer>(
    context: context,
    builder: (context) =>
        MoodCheckInDialog(activity: activity, phase: 'Before'),
  );
  if (answer == null || !context.mounted) return null;
  return MoodTrackerStore.start(
    profileId: profile.id,
    activity: activity,
    beforeMood: answer.mood,
  );
}

class ActivityCompletedDialog extends StatelessWidget {
  const ActivityCompletedDialog({required this.activity, super.key});

  final String activity;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(
        Icons.celebration_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 40,
      ),
      title: const Text('Activity Completed'),
      content: Text(
        'Well done! You saved your $activity and finished the check-in.',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}

class ActivityMoodScope extends StatefulWidget {
  const ActivityMoodScope({
    required this.session,
    required this.child,
    super.key,
  });

  final MoodSession? session;
  final Widget child;

  @override
  State<ActivityMoodScope> createState() => _ActivityMoodScopeState();
}

class _ActivityMoodScopeState extends State<ActivityMoodScope> {
  bool _allowPop = false;
  bool _isCompleting = false;

  Future<void> _completeSession() async {
    final session = widget.session;
    if (session == null || _isCompleting) return;
    _isCompleting = true;

    final answer = await showDialog<MoodCheckInAnswer>(
      context: context,
      builder: (context) =>
          MoodCheckInDialog(activity: session.activity, phase: 'After'),
    );
    if (!mounted) return;

    try {
      await MoodTrackerStore.complete(
        profileId: session.profileId,
        sessionId: session.id,
        afterMood: answer?.mood,
      );
      if (!mounted) return;
      setState(() => _allowPop = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) Navigator.of(context).pop();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isCompleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your mood check-in: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: widget.session == null || _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_completeSession());
      },
      child: widget.child,
    );
  }
}

class HobbyHomePage extends StatefulWidget {
  const HobbyHomePage({super.key});

  @override
  State<HobbyHomePage> createState() => _HobbyHomePageState();
}

class _HobbyHomePageState extends State<HobbyHomePage> {
  late Future<ProfileSession> _profileSession;
  int _tabIndex = 0;
  int _generation = 0;

  void _openTab(int index) {
    setState(() {
      _tabIndex = index;
      _generation++;
    });
  }

  static const _navItems = <({String label, IconData icon})>[
    (label: 'Home', icon: Icons.home_rounded),
    (label: 'Hobbies', icon: Icons.apps_rounded),
    (label: 'Gallery', icon: Icons.collections_bookmark_outlined),
    (label: 'Journal', icon: Icons.menu_book_rounded),
    (label: 'Quiz', icon: Icons.quiz_rounded),
    (label: 'Progress', icon: Icons.bar_chart_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _profileSession = ProfileStore.loadSession();
  }

  Future<void> _selectProfile(UserProfile profile) async {
    try {
      final session = await ProfileStore.select(profile.id);
      if (mounted) {
      setState(() {
        _profileSession = Future.value(session);
      });
    }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not switch profiles: $error')),
      );
    }
  }

  Future<void> _addProfile() async {
    final controller = TextEditingController();
    try {
      final name = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Add a profile'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Profile name',
              hintText: 'For example, Teacher',
            ),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Create profile'),
            ),
          ],
        ),
      );
      if (name == null) return;
      final session = await ProfileStore.create(name);
      if (mounted) {
      setState(() {
        _profileSession = Future.value(session);
      });
    }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create profile: $error')),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _tryAsTeacher() async {
    try {
      final session = await ProfileStore.ensureTeacher();
      if (!mounted) return;
      setState(() {
      _profileSession = Future.value(session);
    });
      await showDialog<void>(
        context: context,
        builder: (context) => const TeacherWelcomeDialog(),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open Teacher mode: $error')),
      );
    }
  }

  Future<void> _switchToStudent() async {
    try {
      final session = await ProfileStore.ensureStudent();
      if (mounted) {
      setState(() {
        _profileSession = Future.value(session);
      });
    }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not switch profile: $error')),
      );
    }
  }

  Widget _buildTeacherCard(BuildContext context, UserProfile profile) {
    final colorScheme = Theme.of(context).colorScheme;
    final isTeacher = profile.name.toLowerCase() == 'teacher';
    return Container(
      key: const ValueKey('teacher-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTeacher
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school_rounded, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                isTeacher ? 'Teacher quick start' : 'Teachers can try',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (isTeacher) ...[
            for (var i = 0; i < teacherSteps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${i + 1}. ${teacherSteps[i]}'),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('switch-to-me-button'),
              onPressed: _switchToStudent,
              icon: const Icon(Icons.person_rounded),
              label: const Text('Switch back to Me'),
            ),
          ] else ...[
            Text(
              'One tap opens a separate Teacher space to try every hobby, '
              'save artwork, and complete the quiz.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const ValueKey('teacher-try-button'),
              onPressed: _tryAsTeacher,
              icon: const Icon(Icons.school_rounded),
              label: const Text('Try as Teacher'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openActivity(
    BuildContext context,
    String activity,
    UserProfile profile,
  ) async {
    await openHobbyActivity(context, profile: profile, hobby: activity);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProfileSession>(
      future: _profileSession,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Your local profiles could not be loaded.'),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => setState(
                        () => _profileSession = ProfileStore.loadSession(),
                      ),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text('Loading your local profile…')),
          );
        }
        return _buildShell(context, snapshot.data!);
      },
    );
  }

  Widget _buildDailyChallengeCard(
    BuildContext context,
    DailyChallenge challenge,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('daily-challenge-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Daily Challenge',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onPrimaryContainer,
                    ),
              ),
              const Spacer(),
              Text(
                challenge.dateKey,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Drawing: ${challenge.drawing.name} — ${challenge.drawing.prompt}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Mandala: ${challenge.mandala.name}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Makeup: ${challenge.makeup.name}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'New designs every day. Yesterday’s saved artwork stays in My Gallery.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildHome(BuildContext context, ProfileSession session) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width >= 980
        ? 300.0
        : width >= 680
        ? (width - 72) / 2
        : width - 40;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'HobbyHunt',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      PopupMenuButton<UserProfile>(
                        tooltip: 'Switch profile',
                        onSelected: (profile) => _selectProfile(profile),
                        itemBuilder: (context) => [
                          for (final profile in session.profiles)
                            PopupMenuItem(
                              value: profile,
                              child: Row(
                                children: [
                                  Icon(
                                    profile.id == session.activeProfile.id
                                        ? Icons.check_circle_rounded
                                        : Icons.person_outline_rounded,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(profile.name),
                                ],
                              ),
                            ),
                        ],
                        child: Chip(
                          avatar: const Icon(Icons.person_rounded, size: 18),
                          label: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Text(
                              session.activeProfile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Add profile',
                        onPressed: _addProfile,
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                      ),
                      IconButton(
                        tooltip: 'Progress',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                ProgressPage(profile: session.activeProfile),
                          ),
                        ),
                        icon: const Icon(Icons.bar_chart_rounded),
                      ),
                      IconButton(
                        tooltip: 'My Gallery',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                MyGalleryPage(profile: session.activeProfile),
                          ),
                        ),
                        icon: const Icon(Icons.collections_bookmark_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                  Text(
                    'A little creativity goes a long way.',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pick something fun and make it your own.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildDailyChallengeCard(context, DailyChallenge.today()),
                  const SizedBox(height: 14),
                  _buildTeacherCard(context, session.activeProfile),
                  const SizedBox(height: 28),
                  Text(
                    'My hobbies',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final hobby in HobbyCatalog.all)
                        SizedBox(
                          width: cardWidth,
                          child: HobbyActivityCard(
                            title: hobby.name,
                            subtitle: hobby.tagline,
                            icon: hobby.icon,
                            color: hobby.color,
                            iconColor: hobby.iconColor,
                            actionLabel: hobby.actionLabel,
                            onTap: () => _openActivity(
                              context,
                              hobby.name,
                              session.activeProfile,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSevenDayChallengeSection(context, session.activeProfile),
                  const SizedBox(height: 24),
                  _buildHomeNavigation(context),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'No pressure. Just try something you enjoy.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildSevenDayChallengeSection(
    BuildContext context,
    UserProfile profile,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('seven-day-challenge-section'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                '7-day challenge',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'A new idea each day for all six hobbies. Save your work to '
            'mark that day complete.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Object>>(
            future: Future.wait<Object>([
              SevenDayChallengeStore.currentDay(),
              SevenDayChallengeStore.load(profileId: profile.id),
            ]),
            builder: (context, snapshot) {
              final day = snapshot.data?[0] as int? ?? 1;
              final progress = snapshot.data?[1]
                      as Map<String, Set<int>>? ??
                  const <String, Set<int>>{};
              return Column(
                children: [
                  for (final hobby in HobbyCatalog.all) ...[
                    _buildChallengeRow(
                      context,
                      profile: profile,
                      hobby: hobby.name,
                      icon: hobby.icon,
                      day: day,
                      completedDays: progress[hobby.name] ?? const <int>{},
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeRow(
    BuildContext context, {
    required UserProfile profile,
    required String hobby,
    required IconData icon,
    required int day,
    required Set<int> completedDays,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final challenges = HobbyChallenges.forHobby(hobby);
    final today = challenges[day - 1];
    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$hobby · Day $day of 7 (${completedDays.length}/7 done)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${today.title}: ${today.hint}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          key: ValueKey('challenge-start-$hobby'),
          onPressed: () => _openActivity(context, hobby, profile),
          child: const Text('Start'),
        ),
      ],
    );
  }

  Widget _buildHomeNavigation(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 1; i < _navItems.length; i++)
          ActionChip(
            key: ValueKey(
              'nav-${_navItems[i].label.toLowerCase().replaceAll(" ", "-")}',
            ),
            avatar: Icon(_navItems[i].icon, size: 18),
            label: Text(_navItems[i].label),
            onPressed: () => _openTab(i),
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
      ],
    );
  }

  Widget _buildShell(BuildContext context, ProfileSession session) {
    final profile = session.activeProfile;
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildHome(context, session),
          HobbiesPage(profile: profile),
          MyGalleryPage(key: ValueKey('gallery-$_generation'), profile: profile),
          JournalPage(key: ValueKey('journal-$_generation'), profile: profile),
          QuizPage(key: ValueKey('quiz-$_generation'), profile: profile),
          ProgressPage(key: ValueKey('progress-$_generation'), profile: profile),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: _openTab,
        destinations: [
          for (final item in _navItems)
            NavigationDestination(icon: Icon(item.icon), label: item.label),
        ],
      ),
    );
  }
}

class HobbyActivityCard extends StatelessWidget {
  const HobbyActivityCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.actionLabel,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: iconColor, size: 27),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: const Color(0xFF57515D), height: 1.35),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      actionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: iconColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, color: iconColor, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DrawingStudioPage extends StatefulWidget {
  const DrawingStudioPage({
    this.profile = ProfileStore.defaultProfile,
    this.moodSession,
    super.key,
  });

  final UserProfile profile;
  final MoodSession? moodSession;

  @override
  State<DrawingStudioPage> createState() => _DrawingStudioPageState();
}

class _DrawingStudioPageState extends State<DrawingStudioPage> {
  late final DailyChallenge _dailyChallenge = DailyChallenge.today();
  late final List<DrawingColor> _colors = _dailyChallenge.drawing.palette;

  final List<DrawingStroke> _strokes = [];
  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final GlobalKey<PreviousArtworkPanelState> _previousArtworkKey = GlobalKey();
  late Color _selectedColor = _colors.first.color;
  double _brushSize = 6;
  bool _isErasing = false;
  bool _isSaving = false;
  int? _activePointer;
  DrawingStroke? _activeStroke;

  void _startStroke(PointerEvent event) {
    if (_activePointer != null) return;

    _activePointer = event.pointer;
    final stroke = DrawingStroke(
      color: _isErasing ? Colors.white : _selectedColor,
      width: _isErasing ? 22 : _brushSize,
      points: [event.localPosition],
    );
    setState(() {
      _strokes.add(stroke);
      _activeStroke = stroke;
    });
  }

  void _extendStroke(PointerEvent event) {
    if (event.pointer != _activePointer || _activeStroke == null) return;
    setState(() => _activeStroke!.points.add(event.localPosition));
  }

  void _finishStroke(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    _activeStroke = null;
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
  }

  Future<void> _startNewDrawing() async {
    try {
      final moodSession = await _startMoodSession(
        context,
        profile: widget.profile,
        activity: 'Drawing',
      );
      if (!mounted || moodSession == null) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => DrawingStudioPage(
            profile: widget.profile,
            moodSession: moodSession,
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start a new drawing: $error')),
      );
    }
  }

  Future<void> _clearCanvas() async {
    if (_strokes.isEmpty) return;
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start fresh?'),
        content: const Text('This will clear everything on your canvas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep drawing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear canvas'),
          ),
        ],
      ),
    );
    if (shouldClear == true && mounted) {
      setState(() {
        _strokes.clear();
        _activePointer = null;
        _activeStroke = null;
      });
    }
  }

  Future<void> _saveDrawing() async {
    if (_strokes.isEmpty || _isSaving) return;

    final renderObject = _canvasBoundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The drawing canvas is not ready yet.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    late SavedDrawing savedDrawing;
    try {
      savedDrawing = await DrawingGalleryStore.save(
        profileId: widget.profile.id,
        canvasSize: renderObject.size,
        strokes: List<DrawingStroke>.unmodifiable(
          _strokes.map(
            (stroke) => DrawingStroke(
              color: stroke.color,
              width: stroke.width,
              points: List<Offset>.unmodifiable(stroke.points),
            ),
          ),
        ),
      );
      await SevenDayChallengeStore.completeToday(
        profileId: widget.profile.id,
        hobby: 'Drawing',
      );
      if (!mounted) return;
      _previousArtworkKey.currentState?.reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved to your gallery. Older drawings are safe.'),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your drawing: $error')),
      );
      return;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    final reflection = await showDialog<DrawingReflection>(
      context: context,
      builder: (context) => const DrawingReflectionDialog(),
    );
    if (reflection == null || !mounted) return;

    try {
      await DrawingGalleryStore.saveReflection(
        profileId: widget.profile.id,
        drawingId: savedDrawing.id,
        feeling: reflection.feeling.label,
        enjoyment: reflection.enjoyment.label,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) =>
            const ActivityCompletedDialog(activity: 'drawing'),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Drawing saved, but reflection failed: $error')),
      );
    }
  }

  Widget _buildControls(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Your tools',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _strokes.isEmpty || _isSaving ? null : _saveDrawing,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving…' : 'Save drawing'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _startNewDrawing,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Start new drawing'),
              ),
            ),
            const SizedBox(height: 14),
            Text('Pick a color', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in _colors)
                  Tooltip(
                    message: option.name,
                    child: Semantics(
                      button: true,
                      label: option.name,
                      selected: _selectedColor == option.color && !_isErasing,
                      child: InkWell(
                        onTap: () => setState(() {
                          _selectedColor = option.color;
                          _isErasing = false;
                        }),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: option.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  _selectedColor == option.color && !_isErasing
                                  ? colorScheme.onSurface
                                  : Colors.white,
                              width:
                                  _selectedColor == option.color && !_isErasing
                                  ? 3
                                  : 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  'Brush size',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                Text('${_brushSize.round()} px'),
              ],
            ),
            Slider(
              key: const ValueKey('brush-size-slider'),
              min: 2,
              max: 24,
              divisions: 11,
              value: _brushSize,
              label: '${_brushSize.round()} px',
              onChanged: (value) => setState(() {
                _brushSize = value;
                _isErasing = false;
              }),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Tooltip(
                  message: 'Undo',
                  child: OutlinedButton.icon(
                    onPressed: _strokes.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Undo'),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _isErasing = !_isErasing),
                  icon: Icon(
                    _isErasing
                        ? Icons.brush_rounded
                        : Icons.auto_fix_high_rounded,
                    size: 18,
                  ),
                  label: Text(_isErasing ? 'Drawing' : 'Eraser'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _isErasing
                        ? colorScheme.secondaryContainer
                        : null,
                  ),
                ),
                TextButton.icon(
                  onPressed: _clearCanvas,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvas() {
    return Container(
      key: const ValueKey('drawing-canvas-frame'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8E1EC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Listener(
        key: const ValueKey('drawing-canvas'),
        onPointerDown: _startStroke,
        onPointerMove: _extendStroke,
        onPointerUp: _finishStroke,
        onPointerCancel: _finishStroke,
        child: RepaintBoundary(
          key: _canvasBoundaryKey,
          child: CustomPaint(
            painter: DrawingCanvasPainter(
              List<DrawingStroke>.unmodifiable(_strokes),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _withCtrlSSave(
      onSave: _saveDrawing,
      child: ActivityMoodScope(
        session: widget.moodSession,
        child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Drawing Studio'),
          centerTitle: false,
          actions: [
            IconButton(
              tooltip: 'My Gallery',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => MyGalleryPage(profile: widget.profile),
                ),
              ),
              icon: const Icon(Icons.collections_bookmark_outlined),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                DailyChallengeBanner(
                  label: 'Today’s drawing: ${_dailyChallenge.drawing.name}',
                  detail: _dailyChallenge.drawing.prompt,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 760) {
                        return Row(
                          children: [
                            Expanded(child: _buildCanvas()),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 300,
                              child: Column(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: _buildControls(context)),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    flex: 1,
                                    child: PreviousArtworkPanel(
                                      key: _previousArtworkKey,
                                      profileId: widget.profile.id,
                                      type: GalleryArtworkType.drawing,
                                      horizontal: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Expanded(child: _buildCanvas()),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 96,
                            child: PreviousArtworkPanel(
                              key: _previousArtworkKey,
                              profileId: widget.profile.id,
                              type: GalleryArtworkType.drawing,
                              horizontal: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(height: 218, child: _buildControls(context)),
                        ],
                      );
                    },
                  ),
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

class DrawingColor {
  const DrawingColor(this.name, this.color);

  final String name;
  final Color color;
}

class DrawingStroke {
  DrawingStroke({
    required this.color,
    required this.width,
    required this.points,
  });

  final Color color;
  final double width;
  final List<Offset> points;
}

class DrawingCanvasPainter extends CustomPainter {
  const DrawingCanvasPainter(this.strokes);

  final List<DrawingStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;

      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          Paint()..color = stroke.color,
        );
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DrawingCanvasPainter oldDelegate) =>
      oldDelegate.strokes != strokes;
}

class MandalaArtPage extends StatefulWidget {
  const MandalaArtPage({
    this.profile = ProfileStore.defaultProfile,
    this.moodSession,
    this.initialDesign,
    super.key,
  });

  final UserProfile profile;
  final MoodSession? moodSession;
  final MandalaDesign? initialDesign;

  @override
  State<MandalaArtPage> createState() => _MandalaArtPageState();
}

class _MandalaArtPageState extends State<MandalaArtPage> {
  static const _designs = DailyChallenge.mandalaDesigns;
  late final DailyChallenge _dailyChallenge = DailyChallenge.today();

  static const _palette = <DrawingColor>[
    DrawingColor('Violet', Color(0xFF7850B4)),
    DrawingColor('Coral', Color(0xFFE97867)),
    DrawingColor('Blue', Color(0xFF4A83C5)),
    DrawingColor('Green', Color(0xFF4D9A78)),
    DrawingColor('Sunshine', Color(0xFFE5AF3B)),
    DrawingColor('Rose', Color(0xFFD85A83)),
  ];

  late MandalaDesign _design;
  Color _selectedColor = _palette.first.color;
  late List<List<Color?>> _coloredPetals;
  Color? _centerColor;
  bool _isSaving = false;
  final GlobalKey<PreviousArtworkPanelState> _previousArtworkKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _design = widget.initialDesign ?? _dailyChallenge.mandala;
    _coloredPetals = _emptyColoring(_design);
  }

  List<List<Color?>> _emptyColoring(MandalaDesign design) => [
    for (final count in design.petalCounts) List<Color?>.filled(count, null),
  ];

  int get _filledSections =>
      _coloredPetals.fold(
        0,
        (total, ring) => total + ring.whereType<Color>().length,
      ) +
      (_centerColor == null ? 0 : 1);

  void _selectDesign(MandalaDesign design) {
    if (_design == design) return;
    setState(() {
      _design = design;
      _coloredPetals = _emptyColoring(design);
      _centerColor = null;
    });
  }

  void _fillAt(Offset point, double side) {
    final center = Offset(side / 2, side / 2);
    final dx = point.dx - center.dx;
    final dy = point.dy - center.dy;
    final radius = math.sqrt(dx * dx + dy * dy) / (side / 2);

    if (radius < 0.13) {
      setState(() => _centerColor = _selectedColor);
      return;
    }
    if (radius > 0.9) return;

    const ringRadii = [0.27, 0.51, 0.74];
    var ringIndex = 0;
    for (var index = 1; index < ringRadii.length; index++) {
      if ((radius - ringRadii[index]).abs() <
          (radius - ringRadii[ringIndex]).abs()) {
        ringIndex = index;
      }
    }

    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;
    final count = _design.petalCounts[ringIndex];
    final petalIndex = (angle / (math.pi * 2) * count).floor() % count;
    setState(() => _coloredPetals[ringIndex][petalIndex] = _selectedColor);
  }

  void _resetDesign() {
    setState(() {
      _coloredPetals = _emptyColoring(_design);
      _centerColor = null;
    });
  }

  Future<void> _startNewMandala() async {
    final currentIndex = _designs.indexWhere(
      (design) => design.name == _design.name,
    );
    final nextDesign = _designs[(currentIndex + 1) % _designs.length];
    try {
      final moodSession = await _startMoodSession(
        context,
        profile: widget.profile,
        activity: 'Mandala Art',
      );
      if (!mounted || moodSession == null) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => MandalaArtPage(
            profile: widget.profile,
            moodSession: moodSession,
            initialDesign: nextDesign,
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start a new mandala: $error')),
      );
    }
  }

  Future<void> _saveMandala() async {
    if (_filledSections == 0 || _isSaving) return;
    setState(() => _isSaving = true);
    late SavedMandala savedMandala;
    try {
      savedMandala = await MandalaGalleryStore.save(
        profileId: widget.profile.id,
        design: _design,
        coloredPetals: List<List<Color?>>.unmodifiable(
          _coloredPetals.map(List<Color?>.unmodifiable),
        ),
        centerColor: _centerColor,
      );
      await SevenDayChallengeStore.completeToday(
        profileId: widget.profile.id,
        hobby: 'Mandala Art',
      );
      if (!mounted) return;
      _previousArtworkKey.currentState?.reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mandala saved to My Gallery. Older creations are safe.',
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your mandala: $error')),
      );
      return;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    final reflection = await showDialog<MandalaReflection>(
      context: context,
      builder: (context) => const MandalaReflectionDialog(),
    );
    if (reflection == null || !mounted) return;

    try {
      await MandalaGalleryStore.saveReflection(
        profileId: widget.profile.id,
        mandalaId: savedMandala.id,
        colorMood: reflection.colorMood.label,
        relaxation: reflection.relaxation.label,
        enjoyment: reflection.enjoyment.label,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) =>
            const ActivityCompletedDialog(activity: 'mandala'),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mandala saved, but reflection failed: $error')),
      );
    }
  }

  Widget _buildControls(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Make it yours',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _filledSections == 0 || _isSaving
                    ? null
                    : _saveMandala,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving…' : 'Save mandala'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _startNewMandala,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Start new mandala'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose a design',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final design in _designs)
                  ChoiceChip(
                    label: Text(design.name),
                    selected: _design == design,
                    onSelected: (_) => _selectDesign(design),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Pick a color', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final option in _palette)
                  Tooltip(
                    message: option.name,
                    child: Semantics(
                      button: true,
                      label: option.name,
                      selected: _selectedColor == option.color,
                      child: InkWell(
                        onTap: () =>
                            setState(() => _selectedColor = option.color),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: option.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColor == option.color
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.white,
                              width: _selectedColor == option.color ? 3 : 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$_filledSections ${_filledSections == 1 ? 'section' : 'sections'} colored',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: _filledSections == 0 ? null : _resetDesign,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvas() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8E1EC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.min(constraints.maxWidth, constraints.maxHeight);
          return Center(
            child: GestureDetector(
              key: const ValueKey('mandala-canvas'),
              onTapDown: (details) => _fillAt(details.localPosition, side),
              child: CustomPaint(
                size: Size.square(side),
                painter: MandalaPainter(
                  design: _design,
                  coloredPetals: List<List<Color?>>.unmodifiable(
                    _coloredPetals.map(List<Color?>.unmodifiable),
                  ),
                  centerColor: _centerColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _withCtrlSSave(
      onSave: _saveMandala,
      child: ActivityMoodScope(
        session: widget.moodSession,
        child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Mandala Studio'),
          actions: [
            IconButton(
              tooltip: 'My Gallery',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => MyGalleryPage(profile: widget.profile),
                ),
              ),
              icon: const Icon(Icons.collections_bookmark_outlined),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                DailyChallengeBanner(
                  label: 'Today’s mandala: ${_dailyChallenge.mandala.name}',
                  detail: 'A new pattern each day. Your saved mandalas stay safe.',
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 760) {
                        return Row(
                          children: [
                            Expanded(child: _buildCanvas()),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 300,
                              child: Column(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: _buildControls(context)),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    flex: 1,
                                    child: PreviousArtworkPanel(
                                      key: _previousArtworkKey,
                                      profileId: widget.profile.id,
                                      type: GalleryArtworkType.mandala,
                                      horizontal: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Expanded(child: _buildCanvas()),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 96,
                            child: PreviousArtworkPanel(
                              key: _previousArtworkKey,
                              profileId: widget.profile.id,
                              type: GalleryArtworkType.mandala,
                              horizontal: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(height: 230, child: _buildControls(context)),
                        ],
                      );
                    },
                  ),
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

class MandalaDesign {
  const MandalaDesign(this.name, this.petalCounts);

  final String name;
  final List<int> petalCounts;
}

class MandalaPainter extends CustomPainter {
  const MandalaPainter({
    required this.design,
    required this.coloredPetals,
    required this.centerColor,
  });

  static const _ringRadii = [0.27, 0.51, 0.74];
  static const _petalLengths = [0.30, 0.23, 0.18];
  static const _petalWidths = [0.15, 0.105, 0.075];
  static const _outlineColor = Color(0xFF786D7E);

  final MandalaDesign design;
  final List<List<Color?>> coloredPetals;
  final Color? centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final radius = side * 0.46;
    final center = Offset(size.width / 2, size.height / 2);
    final outline = Paint()
      ..color = _outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var ring = 0; ring < design.petalCounts.length; ring++) {
      final count = design.petalCounts[ring];
      for (var petal = 0; petal < count; petal++) {
        final angle = math.pi * 2 * petal / count - math.pi / 2;
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle);
        canvas.translate(radius * _ringRadii[ring], 0);

        final petalRect = Rect.fromCenter(
          center: Offset.zero,
          width: radius * _petalLengths[ring],
          height: radius * _petalWidths[ring],
        );
        canvas.drawOval(
          petalRect,
          Paint()..color = coloredPetals[ring][petal] ?? Colors.white,
        );
        canvas.drawOval(petalRect, outline);
        canvas.restore();
      }
    }

    canvas.drawCircle(
      center,
      radius * 0.12,
      Paint()..color = centerColor ?? const Color(0xFFFFFBFF),
    );
    canvas.drawCircle(center, radius * 0.12, outline);
    for (final ringRadius in const [0.38, 0.63, 0.91]) {
      canvas.drawCircle(center, radius * ringRadius, outline);
    }
  }

  @override
  bool shouldRepaint(covariant MandalaPainter oldDelegate) =>
      oldDelegate.design != design ||
      oldDelegate.coloredPetals != coloredPetals ||
      oldDelegate.centerColor != centerColor;
}

class MakeupArtistPage extends StatefulWidget {
  const MakeupArtistPage({
    this.profile = ProfileStore.defaultProfile,
    this.moodSession,
    super.key,
  });

  final UserProfile profile;
  final MoodSession? moodSession;

  @override
  State<MakeupArtistPage> createState() => _MakeupArtistPageState();
}

class _MakeupArtistPageState extends State<MakeupArtistPage> {
  static const _products = <MakeupProduct>[
    MakeupProduct.lipstick,
    MakeupProduct.eyeshadow,
    MakeupProduct.blush,
  ];

  static const _shades = <MakeupShade>[
    MakeupShade('Rose', Color(0xFFD66C83)),
    MakeupShade('Raspberry', Color(0xFFB63F68)),
    MakeupShade('Coral', Color(0xFFE78369)),
    MakeupShade('Plum', Color(0xFF895A9C)),
    MakeupShade('Lavender', Color(0xFF9A83C7)),
    MakeupShade('Golden', Color(0xFFD9A842)),
    MakeupShade('Peach', Color(0xFFE9A18B)),
    MakeupShade('Cocoa', Color(0xFF8A6559)),
  ];

  late final DailyChallenge _dailyChallenge = DailyChallenge.today();
  Map<MakeupProduct, Color> get _defaultColors => _dailyChallenge.makeup.colors;

  MakeupProduct _selectedProduct = _products.first;
  late Map<MakeupProduct, Color> _productColors;
  bool _isSaving = false;
  final GlobalKey<PreviousArtworkPanelState> _previousArtworkKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _productColors = Map.of(_defaultColors);
  }

  MakeupShade get _selectedShade => _shades.firstWhere(
    (shade) => shade.color == _productColors[_selectedProduct],
  );

  void _resetLook() {
    setState(() {
      _productColors = Map.of(_defaultColors);
      _selectedProduct = _products.first;
    });
  }

  Future<void> _startNewMakeup() async {
    try {
      final moodSession = await _startMoodSession(
        context,
        profile: widget.profile,
        activity: 'Makeup Artist',
      );
      if (!mounted || moodSession == null) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => MakeupArtistPage(
            profile: widget.profile,
            moodSession: moodSession,
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start a new makeup look: $error')),
      );
    }
  }

  Future<void> _saveLook() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    late SavedMakeupLook savedLook;
    try {
      savedLook = await MakeupGalleryStore.save(
        profileId: widget.profile.id,
        lipstick: _productColors[MakeupProduct.lipstick]!,
        eyeshadow: _productColors[MakeupProduct.eyeshadow]!,
        blush: _productColors[MakeupProduct.blush]!,
      );
      await SevenDayChallengeStore.completeToday(
        profileId: widget.profile.id,
        hobby: 'Makeup Artist',
      );
      if (!mounted) return;
      _previousArtworkKey.currentState?.reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Makeup look saved to My Gallery. Older looks are safe.',
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your makeup look: $error')),
      );
      return;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    final reflection = await showDialog<MakeupReflection>(
      context: context,
      builder: (context) => const MakeupReflectionDialog(),
    );
    if (reflection == null || !mounted) return;

    try {
      await MakeupGalleryStore.saveReflection(
        profileId: widget.profile.id,
        lookId: savedLook.id,
        enjoyment: reflection.enjoyment.label,
        ease: reflection.ease.label,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) =>
            const ActivityCompletedDialog(activity: 'makeup look'),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Makeup look saved, but reflection failed: $error'),
        ),
      );
    }
  }

  Widget _buildControls(BuildContext context) {
    final selectedColor = _productColors[_selectedProduct]!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Create a look',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveLook,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving…' : 'Save look'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _startNewMakeup,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Start new makeup'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose a product',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final product in _products)
                  ChoiceChip(
                    label: Text(product.name),
                    selected: _selectedProduct == product,
                    onSelected: (_) =>
                        setState(() => _selectedProduct = product),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Choose a color',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final shade in _shades)
                  Tooltip(
                    message: shade.name,
                    child: Semantics(
                      button: true,
                      label: shade.name,
                      selected: selectedColor == shade.color,
                      child: InkWell(
                        onTap: () => setState(
                          () => _productColors[_selectedProduct] = shade.color,
                        ),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: shade.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selectedColor == shade.color
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.white,
                              width: selectedColor == shade.color ? 3 : 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_selectedProduct.name} • ${_selectedShade.name}',
                    key: const ValueKey('makeup-selection'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: _resetLook,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFace() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEEDFDA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.min(constraints.maxWidth, constraints.maxHeight);
          return Center(
            child: CustomPaint(
              key: const ValueKey('makeup-face'),
              size: Size.square(side),
              painter: MakeupFacePainter(
                lipstick: _productColors[_products[0]]!,
                eyeshadow: _productColors[_products[1]]!,
                blush: _productColors[_products[2]]!,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _withCtrlSSave(
      onSave: _saveLook,
      child: ActivityMoodScope(
        session: widget.moodSession,
        child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Makeup Artist Studio'),
          actions: [
            IconButton(
              tooltip: 'My Gallery',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => MyGalleryPage(profile: widget.profile),
                ),
              ),
              icon: const Icon(Icons.collections_bookmark_outlined),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                DailyChallengeBanner(
                  label: 'Today’s look: ${_dailyChallenge.makeup.name}',
                  detail: 'A fresh look each day. Past looks stay in My Gallery.',
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 760) {
                        return Row(
                          children: [
                            Expanded(child: _buildFace()),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 300,
                              child: Column(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: _buildControls(context)),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    flex: 1,
                                    child: PreviousArtworkPanel(
                                      key: _previousArtworkKey,
                                      profileId: widget.profile.id,
                                      type: GalleryArtworkType.makeup,
                                      horizontal: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Expanded(child: _buildFace()),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 96,
                            child: PreviousArtworkPanel(
                              key: _previousArtworkKey,
                              profileId: widget.profile.id,
                              type: GalleryArtworkType.makeup,
                              horizontal: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(height: 230, child: _buildControls(context)),
                        ],
                      );
                    },
                  ),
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

enum MakeupProduct {
  lipstick('Lipstick'),
  eyeshadow('Eyeshadow'),
  blush('Blush');

  const MakeupProduct(this.name);
  final String name;
}

class MakeupShade {
  const MakeupShade(this.name, this.color);

  final String name;
  final Color color;
}

class MakeupFacePainter extends CustomPainter {
  const MakeupFacePainter({
    required this.lipstick,
    required this.eyeshadow,
    required this.blush,
  });

  final Color lipstick;
  final Color eyeshadow;
  final Color blush;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(side);

    final hairPaint = Paint()..color = const Color(0xFF493846);
    final skinPaint = Paint()..color = const Color(0xFFF2C9AA);
    final faceOutline = Paint()
      ..color = const Color(0xFF9D7161)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.004;

    final shoulders = Path()
      ..moveTo(-0.31, 0.48)
      ..quadraticBezierTo(-0.28, 0.34, -0.12, 0.32)
      ..lineTo(0.12, 0.32)
      ..quadraticBezierTo(0.28, 0.34, 0.31, 0.48)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = const Color(0xFFC9B5D9));
    canvas.drawRect(
      Rect.fromCenter(center: const Offset(0, 0.36), width: 0.16, height: 0.18),
      skinPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, -0.02),
        width: 0.68,
        height: 0.86,
      ),
      hairPaint,
    );

    final face = Path()
      ..moveTo(0, -0.37)
      ..cubicTo(0.20, -0.39, 0.30, -0.19, 0.26, 0.08)
      ..cubicTo(0.23, 0.27, 0.10, 0.37, 0, 0.39)
      ..cubicTo(-0.10, 0.37, -0.23, 0.27, -0.26, 0.08)
      ..cubicTo(-0.30, -0.19, -0.20, -0.39, 0, -0.37)
      ..close();
    canvas.drawPath(face, skinPaint);
    canvas.drawPath(face, faceOutline);

    final shadowPaint = Paint()..color = eyeshadow.withValues(alpha: 0.62);
    for (final x in const [-0.12, 0.12]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, -0.075), width: 0.15, height: 0.075),
        shadowPaint,
      );
    }

    final browPaint = Paint()
      ..color = const Color(0xFF59433D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.009
      ..strokeCap = StrokeCap.round;
    for (final x in const [-0.12, 0.12]) {
      final brow = Path()
        ..moveTo(x - 0.065, -0.13)
        ..quadraticBezierTo(x, -0.17, x + 0.065, -0.13);
      canvas.drawPath(brow, browPaint);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, -0.075), width: 0.095, height: 0.025),
        Paint()..color = const Color(0xFFFFFDFB),
      );
      canvas.drawCircle(
        Offset(x, -0.075),
        0.013,
        Paint()..color = const Color(0xFF493846),
      );
    }

    final blushPaint = Paint()..color = blush.withValues(alpha: 0.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(-0.18, 0.095),
        width: 0.12,
        height: 0.065,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0.18, 0.095),
        width: 0.12,
        height: 0.065,
      ),
      blushPaint,
    );

    final nosePaint = Paint()
      ..color = const Color(0xFFB47F6F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.004
      ..strokeCap = StrokeCap.round;
    final nose = Path()
      ..moveTo(0, -0.04)
      ..quadraticBezierTo(-0.012, 0.07, -0.028, 0.105)
      ..quadraticBezierTo(0, 0.13, 0.028, 0.105);
    canvas.drawPath(nose, nosePaint);

    final lips = Path()
      ..moveTo(-0.09, 0.205)
      ..cubicTo(-0.055, 0.17, -0.025, 0.18, 0, 0.195)
      ..cubicTo(0.025, 0.18, 0.055, 0.17, 0.09, 0.205)
      ..cubicTo(0.06, 0.25, 0.025, 0.255, 0, 0.25)
      ..cubicTo(-0.025, 0.255, -0.06, 0.25, -0.09, 0.205)
      ..close();
    canvas.drawPath(lips, Paint()..color = lipstick);
    canvas.drawPath(lips, faceOutline);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MakeupFacePainter oldDelegate) =>
      oldDelegate.lipstick != lipstick ||
      oldDelegate.eyeshadow != eyeshadow ||
      oldDelegate.blush != blush;
}

class DrawingGalleryStore {
  const DrawingGalleryStore._();

  static const storageKey = 'hobby_hunt.saved_drawings';

  static Future<List<SavedDrawing>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(SavedDrawing.fromJson)
        .where((drawing) => drawing.profileId == profileId)
        .toList();
  }

  static Future<SavedDrawing> save({
    String profileId = ProfileStore.defaultProfileId,
    required Size canvasSize,
    required List<DrawingStroke> strokes,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final savedAt = DateTime.now();
    final drawing = SavedDrawing(
      id: '${savedAt.microsecondsSinceEpoch}-${records.length}',
      profileId: profileId,
      savedAt: savedAt,
      canvasWidth: canvasSize.width,
      canvasHeight: canvasSize.height,
      strokes: strokes,
    );

    records.add(drawing.toJson());
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the save.');
    }
    return drawing;
  }

  static Future<SavedDrawing> saveReflection({
    required String profileId,
    required String drawingId,
    required String feeling,
    required String enjoyment,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final index = records.indexWhere((encoded) {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      return data['id'] == drawingId &&
          (data['profileId'] as String? ?? ProfileStore.defaultProfileId) ==
              profileId;
    });
    if (index < 0) {
      throw StateError('The saved drawing could not be found.');
    }

    final drawing = SavedDrawing.fromJson(records[index]);
    final updatedDrawing = SavedDrawing(
      id: drawing.id,
      profileId: drawing.profileId,
      savedAt: drawing.savedAt,
      canvasWidth: drawing.canvasWidth,
      canvasHeight: drawing.canvasHeight,
      strokes: drawing.strokes,
      feeling: feeling,
      enjoyment: enjoyment,
    );
    records[index] = updatedDrawing.toJson();
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the reflection save.');
    }
    return updatedDrawing;
  }
}

class SavedDrawing {
  const SavedDrawing({
    required this.id,
    this.profileId = ProfileStore.defaultProfileId,
    required this.savedAt,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.strokes,
    this.feeling,
    this.enjoyment,
  });

  final String id;
  final String profileId;
  final DateTime savedAt;
  final double canvasWidth;
  final double canvasHeight;
  final List<DrawingStroke> strokes;
  final String? feeling;
  final String? enjoyment;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'savedAt': savedAt.toIso8601String(),
    'canvasWidth': canvasWidth,
    'canvasHeight': canvasHeight,
    'feeling': feeling,
    'enjoyment': enjoyment,
    'strokes': [
      for (final stroke in strokes)
        {
          'color': stroke.color.toARGB32(),
          'width': stroke.width,
          'points': [
            for (final point in stroke.points) [point.dx, point.dy],
          ],
        },
    ],
  });

  factory SavedDrawing.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    final canvasWidth = (data['canvasWidth'] as num).toDouble();
    final canvasHeight = (data['canvasHeight'] as num).toDouble();
    if (canvasWidth <= 0 || canvasHeight <= 0) {
      throw const FormatException(
        'Saved drawing has invalid canvas dimensions.',
      );
    }

    final rawStrokes = data['strokes'] as List<dynamic>;
    return SavedDrawing(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      savedAt: DateTime.parse(data['savedAt'] as String),
      canvasWidth: canvasWidth,
      canvasHeight: canvasHeight,
      feeling: data['feeling'] as String?,
      enjoyment: data['enjoyment'] as String?,
      strokes: [
        for (final rawStroke in rawStrokes)
          _decodeStroke(rawStroke as Map<String, dynamic>),
      ],
    );
  }

  static DrawingStroke _decodeStroke(Map<String, dynamic> data) {
    final rawPoints = data['points'] as List<dynamic>;
    return DrawingStroke(
      color: Color((data['color'] as num).toInt()),
      width: (data['width'] as num).toDouble(),
      points: [
        for (final rawPoint in rawPoints)
          Offset(
            ((rawPoint as List<dynamic>)[0] as num).toDouble(),
            (rawPoint[1] as num).toDouble(),
          ),
      ],
    );
  }
}

enum DrawingFeeling {
  relaxed('Relaxed'),
  happy('Happy'),
  focused('Focused'),
  restless('Restless'),
  tired('Tired');

  const DrawingFeeling(this.label);

  final String label;
}

enum DrawingEnjoyment {
  yes('Yes, I did!'),
  aLittle('A little'),
  notReally('Not really');

  const DrawingEnjoyment(this.label);

  final String label;
}

class DrawingReflection {
  const DrawingReflection({required this.feeling, required this.enjoyment});

  final DrawingFeeling feeling;
  final DrawingEnjoyment enjoyment;
}

class DrawingReflectionDialog extends StatefulWidget {
  const DrawingReflectionDialog({super.key});

  @override
  State<DrawingReflectionDialog> createState() =>
      _DrawingReflectionDialogState();
}

class _DrawingReflectionDialogState extends State<DrawingReflectionDialog> {
  DrawingFeeling? _feeling;
  DrawingEnjoyment? _enjoyment;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('A quick drawing check-in'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How did drawing feel?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final feeling in DrawingFeeling.values)
                  ChoiceChip(
                    label: Text(feeling.label),
                    selected: _feeling == feeling,
                    onSelected: (_) => setState(() => _feeling = feeling),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Did you enjoy it?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final enjoyment in DrawingEnjoyment.values)
                  ChoiceChip(
                    label: Text(enjoyment.label),
                    selected: _enjoyment == enjoyment,
                    onSelected: (_) => setState(() => _enjoyment = enjoyment),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Skip for now'),
        ),
        FilledButton(
          onPressed: _feeling == null || _enjoyment == null
              ? null
              : () => Navigator.pop(
                  context,
                  DrawingReflection(feeling: _feeling!, enjoyment: _enjoyment!),
                ),
          child: const Text('Save reflection'),
        ),
      ],
    );
  }
}

enum MandalaColorMood {
  calm('Calm'),
  bright('Bright'),
  playful('Playful'),
  unsure('Not sure');

  const MandalaColorMood(this.label);

  final String label;
}

enum MandalaRelaxation {
  very('Very relaxed'),
  aLittle('A little'),
  notMuch('Not much');

  const MandalaRelaxation(this.label);

  final String label;
}

enum MandalaEnjoyment {
  loved('Loved it'),
  some('Somewhat'),
  notReally('Not really');

  const MandalaEnjoyment(this.label);

  final String label;
}

class MandalaReflection {
  const MandalaReflection({
    required this.colorMood,
    required this.relaxation,
    required this.enjoyment,
  });

  final MandalaColorMood colorMood;
  final MandalaRelaxation relaxation;
  final MandalaEnjoyment enjoyment;
}

class MandalaReflectionDialog extends StatefulWidget {
  const MandalaReflectionDialog({super.key});

  @override
  State<MandalaReflectionDialog> createState() =>
      _MandalaReflectionDialogState();
}

class _MandalaReflectionDialogState extends State<MandalaReflectionDialog> {
  MandalaColorMood? _colorMood;
  MandalaRelaxation? _relaxation;
  MandalaEnjoyment? _enjoyment;

  Widget _choices<T extends Enum>({
    required List<T> options,
    required T? selected,
    required String Function(T) label,
    required ValueChanged<T> onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(label(option)),
            selected: selected == option,
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('A quick mandala check-in'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How did your color choices feel?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            _choices(
              options: MandalaColorMood.values,
              selected: _colorMood,
              label: (option) => option.label,
              onSelected: (value) => setState(() => _colorMood = value),
            ),
            const SizedBox(height: 12),
            Text(
              'How relaxed did you feel?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            _choices(
              options: MandalaRelaxation.values,
              selected: _relaxation,
              label: (option) => option.label,
              onSelected: (value) => setState(() => _relaxation = value),
            ),
            const SizedBox(height: 12),
            Text(
              'How much did you enjoy it?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            _choices(
              options: MandalaEnjoyment.values,
              selected: _enjoyment,
              label: (option) => option.label,
              onSelected: (value) => setState(() => _enjoyment = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Skip for now'),
        ),
        FilledButton(
          onPressed:
              _colorMood == null || _relaxation == null || _enjoyment == null
              ? null
              : () => Navigator.pop(
                  context,
                  MandalaReflection(
                    colorMood: _colorMood!,
                    relaxation: _relaxation!,
                    enjoyment: _enjoyment!,
                  ),
                ),
          child: const Text('Save reflection'),
        ),
      ],
    );
  }
}

enum MakeupQuizEnjoyment {
  yes('Yes!'),
  aLittle('A little'),
  notReally('Not really');

  const MakeupQuizEnjoyment(this.label);

  final String label;
}

enum MakeupQuizEase {
  easy('Easy'),
  mostlyEasy('Mostly easy'),
  tricky('A bit tricky');

  const MakeupQuizEase(this.label);

  final String label;
}

class MakeupReflection {
  const MakeupReflection({required this.enjoyment, required this.ease});

  final MakeupQuizEnjoyment enjoyment;
  final MakeupQuizEase ease;
}

class MakeupReflectionDialog extends StatefulWidget {
  const MakeupReflectionDialog({super.key});

  @override
  State<MakeupReflectionDialog> createState() => _MakeupReflectionDialogState();
}

class _MakeupReflectionDialogState extends State<MakeupReflectionDialog> {
  MakeupQuizEnjoyment? _enjoyment;
  MakeupQuizEase? _ease;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('A quick makeup check-in'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Did you enjoy creating this look?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final option in MakeupQuizEnjoyment.values)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: _enjoyment == option,
                    onSelected: (_) => setState(() => _enjoyment = option),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'How easy did it feel?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final option in MakeupQuizEase.values)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: _ease == option,
                    onSelected: (_) => setState(() => _ease = option),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Skip for now'),
        ),
        FilledButton(
          onPressed: _enjoyment == null || _ease == null
              ? null
              : () => Navigator.pop(
                  context,
                  MakeupReflection(enjoyment: _enjoyment!, ease: _ease!),
                ),
          child: const Text('Save reflection'),
        ),
      ],
    );
  }
}

class MandalaGalleryStore {
  const MandalaGalleryStore._();

  static const storageKey = 'hobby_hunt.saved_mandalas';

  static Future<List<SavedMandala>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(SavedMandala.fromJson)
        .where((mandala) => mandala.profileId == profileId)
        .toList();
  }

  static Future<SavedMandala> save({
    String profileId = ProfileStore.defaultProfileId,
    required MandalaDesign design,
    required List<List<Color?>> coloredPetals,
    required Color? centerColor,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final savedAt = DateTime.now();
    final mandala = SavedMandala(
      id: '${savedAt.microsecondsSinceEpoch}-${records.length}',
      profileId: profileId,
      savedAt: savedAt,
      design: design,
      coloredPetals: coloredPetals,
      centerColor: centerColor,
    );

    records.add(mandala.toJson());
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the save.');
    }
    return mandala;
  }

  static Future<SavedMandala> saveReflection({
    required String profileId,
    required String mandalaId,
    required String colorMood,
    required String relaxation,
    required String enjoyment,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final index = records.indexWhere((encoded) {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      return data['id'] == mandalaId &&
          (data['profileId'] as String? ?? ProfileStore.defaultProfileId) ==
              profileId;
    });
    if (index < 0) {
      throw StateError('The saved mandala could not be found.');
    }

    final mandala = SavedMandala.fromJson(records[index]);
    final updatedMandala = SavedMandala(
      id: mandala.id,
      profileId: mandala.profileId,
      savedAt: mandala.savedAt,
      design: mandala.design,
      coloredPetals: mandala.coloredPetals,
      centerColor: mandala.centerColor,
      colorMood: colorMood,
      relaxation: relaxation,
      enjoyment: enjoyment,
    );
    records[index] = updatedMandala.toJson();
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the reflection save.');
    }
    return updatedMandala;
  }
}

class MakeupGalleryStore {
  const MakeupGalleryStore._();

  static const storageKey = 'hobby_hunt.saved_makeup_looks';

  static Future<List<SavedMakeupLook>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(SavedMakeupLook.fromJson)
        .where((look) => look.profileId == profileId)
        .toList();
  }

  static Future<SavedMakeupLook> save({
    String profileId = ProfileStore.defaultProfileId,
    required Color lipstick,
    required Color eyeshadow,
    required Color blush,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final savedAt = DateTime.now();
    final look = SavedMakeupLook(
      id: '${savedAt.microsecondsSinceEpoch}-${records.length}',
      profileId: profileId,
      savedAt: savedAt,
      lipstick: lipstick,
      eyeshadow: eyeshadow,
      blush: blush,
    );

    records.add(look.toJson());
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the save.');
    }
    return look;
  }

  static Future<SavedMakeupLook> saveReflection({
    required String profileId,
    required String lookId,
    required String enjoyment,
    required String ease,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final index = records.indexWhere((encoded) {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      return data['id'] == lookId &&
          (data['profileId'] as String? ?? ProfileStore.defaultProfileId) ==
              profileId;
    });
    if (index < 0) {
      throw StateError('The saved makeup look could not be found.');
    }

    final look = SavedMakeupLook.fromJson(records[index]);
    final updatedLook = SavedMakeupLook(
      id: look.id,
      profileId: look.profileId,
      savedAt: look.savedAt,
      lipstick: look.lipstick,
      eyeshadow: look.eyeshadow,
      blush: look.blush,
      enjoyment: enjoyment,
      ease: ease,
    );
    records[index] = updatedLook.toJson();
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the reflection save.');
    }
    return updatedLook;
  }
}

class SavedMandala {
  const SavedMandala({
    required this.id,
    this.profileId = ProfileStore.defaultProfileId,
    required this.savedAt,
    required this.design,
    required this.coloredPetals,
    required this.centerColor,
    this.colorMood,
    this.relaxation,
    this.enjoyment,
  });

  final String id;
  final String profileId;
  final DateTime savedAt;
  final MandalaDesign design;
  final List<List<Color?>> coloredPetals;
  final Color? centerColor;
  final String? colorMood;
  final String? relaxation;
  final String? enjoyment;

  int get filledSections =>
      coloredPetals.fold(
        0,
        (total, ring) => total + ring.whereType<Color>().length,
      ) +
      (centerColor == null ? 0 : 1);

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'savedAt': savedAt.toIso8601String(),
    'designName': design.name,
    'petalCounts': design.petalCounts,
    'coloredPetals': [
      for (final ring in coloredPetals)
        [for (final color in ring) color?.toARGB32()],
    ],
    'centerColor': centerColor?.toARGB32(),
    'colorMood': colorMood,
    'relaxation': relaxation,
    'enjoyment': enjoyment,
  });

  factory SavedMandala.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    final petalCounts = [
      for (final count in data['petalCounts'] as List<dynamic>)
        (count as num).toInt(),
    ];
    final rawRings = data['coloredPetals'] as List<dynamic>;
    final coloredPetals = [
      for (final rawRing in rawRings)
        [
          for (final rawColor in rawRing as List<dynamic>)
            rawColor == null ? null : Color((rawColor as num).toInt()),
        ],
    ];
    final centerColor = data['centerColor'];

    return SavedMandala(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      savedAt: DateTime.parse(data['savedAt'] as String),
      design: MandalaDesign(data['designName'] as String, petalCounts),
      coloredPetals: coloredPetals,
      centerColor: centerColor == null
          ? null
          : Color((centerColor as num).toInt()),
      colorMood: data['colorMood'] as String?,
      relaxation: data['relaxation'] as String?,
      enjoyment: data['enjoyment'] as String?,
    );
  }
}

class SavedMakeupLook {
  const SavedMakeupLook({
    required this.id,
    this.profileId = ProfileStore.defaultProfileId,
    required this.savedAt,
    required this.lipstick,
    required this.eyeshadow,
    required this.blush,
    this.enjoyment,
    this.ease,
  });

  final String id;
  final String profileId;
  final DateTime savedAt;
  final Color lipstick;
  final Color eyeshadow;
  final Color blush;
  final String? enjoyment;
  final String? ease;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'savedAt': savedAt.toIso8601String(),
    'lipstick': lipstick.toARGB32(),
    'eyeshadow': eyeshadow.toARGB32(),
    'blush': blush.toARGB32(),
    'enjoyment': enjoyment,
    'ease': ease,
  });

  factory SavedMakeupLook.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return SavedMakeupLook(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      savedAt: DateTime.parse(data['savedAt'] as String),
      lipstick: Color((data['lipstick'] as num).toInt()),
      eyeshadow: Color((data['eyeshadow'] as num).toInt()),
      blush: Color((data['blush'] as num).toInt()),
      enjoyment: data['enjoyment'] as String?,
      ease: data['ease'] as String?,
    );
  }
}

class GalleryItem {
  GalleryItem.drawing(SavedDrawing value)
    : id = 'drawing-${value.id}',
      savedAt = value.savedAt,
      drawing = value,
      mandala = null,
      makeup = null,
      scene = null;

  GalleryItem.mandala(SavedMandala value)
    : id = 'mandala-${value.id}',
      savedAt = value.savedAt,
      drawing = null,
      mandala = value,
      makeup = null,
      scene = null;

  GalleryItem.makeup(SavedMakeupLook value)
    : id = 'makeup-${value.id}',
      savedAt = value.savedAt,
      drawing = null,
      mandala = null,
      makeup = value,
      scene = null;

  GalleryItem.scene(SavedScene value)
    : id = 'scene-${value.id}',
      savedAt = value.savedAt,
      drawing = null,
      mandala = null,
      makeup = null,
      scene = value;

  final String id;
  final DateTime savedAt;
  final SavedDrawing? drawing;
  final SavedMandala? mandala;
  final SavedMakeupLook? makeup;
  final SavedScene? scene;

  String get title {
    if (drawing != null) return 'Drawing';
    if (mandala != null) return 'Mandala Art';
    if (makeup != null) return 'Makeup Look';
    return scene?.hobby ?? 'Artwork';
  }

  Color get accentColor {
    if (drawing != null) return const Color(0xFFF0E8FF);
    if (mandala != null) return const Color(0xFFFFEDE8);
    if (makeup != null) return const Color(0xFFE5F4F0);
    return const Color(0xFFFFF3E0);
  }

  IconData get icon {
    if (drawing != null) return Icons.brush_rounded;
    if (mandala != null) return Icons.blur_circular_rounded;
    if (makeup != null) return Icons.face_retouching_natural_rounded;
    return Icons.auto_awesome_rounded;
  }

  CustomPainter get previewPainter {
    if (drawing != null) return SavedDrawingPainter(drawing!);
    if (mandala != null) return SavedMandalaPainter(mandala!);
    if (makeup != null) return SavedMakeupPainter(makeup!);
    if (scene != null) return SavedScenePainter(scene!);
    throw StateError('Gallery item has no preview.');
  }
}

class ArtworkImageExporter {
  const ArtworkImageExporter._();

  static const _maximumDimension = 1600;

  static Future<Uint8List> toPng(GalleryItem item) async {
    final artworkWidth = item.drawing?.canvasWidth ?? 1024.0;
    final artworkHeight = item.drawing?.canvasHeight ?? 1024.0;
    final scale = math.min(
      1.0,
      _maximumDimension / math.max(artworkWidth, artworkHeight),
    );
    final width = (artworkWidth * scale).round().clamp(1, _maximumDimension);
    final height = (artworkHeight * scale).round().clamp(1, _maximumDimension);
    final size = Size(width.toDouble(), height.toDouble());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    item.previewPainter.paint(canvas, size);

    final picture = recorder.endRecording();
    ui.Image? image;
    try {
      image = await picture.toImage(width, height);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('The artwork could not be encoded as a PNG image.');
      }
      return byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
    } finally {
      image?.dispose();
      picture.dispose();
    }
  }
}

enum GalleryArtworkType { drawing, mandala, makeup, scene }

class PreviousArtworkPanel extends StatefulWidget {
  const PreviousArtworkPanel({
    required this.profileId,
    required this.type,
    required this.horizontal,
    super.key,
  });

  final String profileId;
  final GalleryArtworkType type;
  final bool horizontal;

  @override
  State<PreviousArtworkPanel> createState() => PreviousArtworkPanelState();
}

class PreviousArtworkPanelState extends State<PreviousArtworkPanel> {
  late Future<List<GalleryItem>> _items;

  @override
  void initState() {
    super.initState();
    _items = MyGalleryStore.load(profileId: widget.profileId);
  }

  void reload() {
    setState(() {
      _items = MyGalleryStore.load(profileId: widget.profileId);
    });
  }

  bool _isCurrentType(GalleryItem item) => switch (widget.type) {
    GalleryArtworkType.drawing => item.drawing != null,
    GalleryArtworkType.mandala => item.mandala != null,
    GalleryArtworkType.makeup => item.makeup != null,
    GalleryArtworkType.scene => item.scene != null,
  };

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.type) {
      GalleryArtworkType.drawing => 'Past drawings',
      GalleryArtworkType.mandala => 'Past mandalas',
      GalleryArtworkType.makeup => 'Past makeup looks',
      GalleryArtworkType.scene => 'Past creations',
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<GalleryItem>>(
              future: _items,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Could not load past work: ${snapshot.error}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return Center(
                    child: Text(
                      'Loading saved work…',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }

                final items = snapshot.data!
                    .where(_isCurrentType)
                    .take(5)
                    .toList();
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      'Your saved work will show up here.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (widget.horizontal) {
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemBuilder: (context, index) => PreviousArtworkTile(
                      item: items[index],
                      horizontal: true,
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) => PreviousArtworkTile(
                    item: items[index],
                    horizontal: false,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PreviousArtworkTile extends StatelessWidget {
  const PreviousArtworkTile({
    required this.item,
    required this.horizontal,
    super.key,
  });

  final GalleryItem item;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final date = item.savedAt.toLocal();
    final dateLabel =
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year}';
    final preview = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ColoredBox(
        color: item.accentColor.withValues(alpha: 0.35),
        child: CustomPaint(
          painter: item.previewPainter,
          child: const SizedBox.expand(),
        ),
      ),
    );

    if (horizontal) {
      return InkWell(
        onTap: () => _openArtworkViewer(context, item),
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              Expanded(child: preview),
              const SizedBox(height: 4),
              Text(
                dateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: () => _openArtworkViewer(context, item),
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 70,
        child: Row(
          children: [
            SizedBox(width: 70, height: 70, child: preview),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(dateLabel, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyGalleryStore {
  const MyGalleryStore._();

  static Future<List<GalleryItem>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final drawings = await DrawingGalleryStore.load(profileId: profileId);
    final mandalas = await MandalaGalleryStore.load(profileId: profileId);
    final makeupLooks = await MakeupGalleryStore.load(profileId: profileId);
    final scenes = await SceneGalleryStore.load(profileId: profileId);
    final items = <GalleryItem>[
      for (final drawing in drawings) GalleryItem.drawing(drawing),
      for (final mandala in mandalas) GalleryItem.mandala(mandala),
      for (final look in makeupLooks) GalleryItem.makeup(look),
      for (final scene in scenes) GalleryItem.scene(scene),
    ];
    items.sort((first, second) => second.savedAt.compareTo(first.savedAt));
    return items;
  }
}

void _openArtworkViewer(BuildContext context, GalleryItem item) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => ArtworkViewerPage(item: item),
    ),
  );
}

Future<void> downloadGalleryItem(
  BuildContext context,
  GalleryItem item,
) async {
  try {
    final bytes = await ArtworkImageExporter.toPng(item);
    final safeTitle = item.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final savedAt = item.savedAt.toLocal().millisecondsSinceEpoch;
    final fileName = 'hobbyhunt-$safeTitle-$savedAt.png';
    await artwork_download.downloadArtworkPng(bytes, fileName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloaded $fileName')),
    );
  } on Exception catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not download artwork: $error')),
    );
  }
}

class ArtworkViewerPage extends StatefulWidget {
  const ArtworkViewerPage({required this.item, super.key});

  final GalleryItem item;

  @override
  State<ArtworkViewerPage> createState() => _ArtworkViewerPageState();
}

class _ArtworkViewerPageState extends State<ArtworkViewerPage> {
  bool _isDownloading = false;

  Future<void> _downloadArtwork() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      await downloadGalleryItem(context, widget.item);
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final date = item.savedAt.toLocal();
    final dateLabel =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(item.title),
        actions: [
          if (kIsWeb)
            IconButton(
              tooltip: 'Download image',
              onPressed: _isDownloading ? null : _downloadArtwork,
              icon: _isDownloading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: item.accentColor.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CustomPaint(
                        painter: item.previewPainter,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(item.icon),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        dateLabel,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Read-only preview. Your current canvas is unchanged.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (item.drawing?.feeling != null ||
                      item.drawing?.enjoyment != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Drawing check-in: felt ${item.drawing?.feeling ?? 'not recorded'}; '
                        'enjoyment: ${item.drawing?.enjoyment ?? 'not recorded'}.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  if (item.mandala?.colorMood != null ||
                      item.mandala?.relaxation != null ||
                      item.mandala?.enjoyment != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Mandala check-in: colors ${item.mandala?.colorMood ?? 'not recorded'}, '
                        'relaxation ${item.mandala?.relaxation ?? 'not recorded'}, '
                        'enjoyment ${item.mandala?.enjoyment ?? 'not recorded'}.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  if (item.makeup?.enjoyment != null ||
                      item.makeup?.ease != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Makeup check-in: enjoyment ${item.makeup?.enjoyment ?? 'not recorded'}, '
                        'ease ${item.makeup?.ease ?? 'not recorded'}.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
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

class MyGalleryPage extends StatefulWidget {
  const MyGalleryPage({this.profile = ProfileStore.defaultProfile, super.key});

  final UserProfile profile;

  @override
  State<MyGalleryPage> createState() => _MyGalleryPageState();
}

class _MyGalleryPageState extends State<MyGalleryPage> {
  late Future<List<GalleryItem>> _items;

  @override
  void initState() {
    super.initState();
    _items = MyGalleryStore.load(profileId: widget.profile.id);
  }

  void _reload() {
    setState(() => _items = MyGalleryStore.load(profileId: widget.profile.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('My Gallery'),
      ),
      body: FutureBuilder<List<GalleryItem>>(
        future: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 40),
                    const SizedBox(height: 12),
                    const Text('Your gallery could not be loaded.'),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.collections_bookmark_outlined,
                      size: 54,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your gallery is ready',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Save a drawing, mandala, or makeup look to see it here.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your creative moments',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Drawings, mandalas, and makeup looks',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${items.length} ${items.length == 1 ? 'save' : 'saves'}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1360),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 1100
                            ? 4
                            : constraints.maxWidth >= 760
                            ? 3
                            : constraints.maxWidth >= 520
                            ? 2
                            : 1;
                        return GridView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: items.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: columns <= 2 ? 0.88 : 0.95,
                              ),
                          itemBuilder: (context, index) => SavedGalleryItemTile(
                            item: items[index],
                            key: ValueKey('gallery-item-${items[index].id}'),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SavedGalleryItemTile extends StatelessWidget {
  const SavedGalleryItemTile({required this.item, super.key});

  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    final date = item.savedAt.toLocal();
    final dateLabel =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    final theme = Theme.of(context);
    final itemColor = item.accentColor;
    final itemIcon = item.icon;

    return InkWell(
      onTap: () => _openArtworkViewer(context, item),
      borderRadius: BorderRadius.circular(24),
      child: Card(
        elevation: 0,
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFE8E1EC)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ColoredBox(
                    color: item.drawing != null
                        ? const Color(0xFFFFFBFF)
                        : itemColor.withValues(alpha: 0.4),
                    child: CustomPaint(
                      painter: item.previewPainter,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: itemColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(itemIcon, size: 17),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        key: ValueKey('download-${item.id}'),
                        tooltip: 'Download',
                        icon: const Icon(Icons.download_rounded, size: 20),
                        onPressed: () => downloadGalleryItem(context, item),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SavedDrawingPainter extends CustomPainter {
  const SavedDrawingPainter(this.drawing);

  final SavedDrawing drawing;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / drawing.canvasWidth;
    final scaleY = size.height / drawing.canvasHeight;
    final scale = math.min(scaleX, scaleY);
    final scaledStrokes = [
      for (final stroke in drawing.strokes)
        DrawingStroke(
          color: stroke.color,
          width: stroke.width * scale,
          points: [
            for (final point in stroke.points)
              Offset(point.dx * scaleX, point.dy * scaleY),
          ],
        ),
    ];
    DrawingCanvasPainter(scaledStrokes).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant SavedDrawingPainter oldDelegate) =>
      oldDelegate.drawing.id != drawing.id;
}

class SavedMandalaPainter extends CustomPainter {
  const SavedMandalaPainter(this.mandala);

  final SavedMandala mandala;

  @override
  void paint(Canvas canvas, Size size) {
    MandalaPainter(
      design: mandala.design,
      coloredPetals: mandala.coloredPetals,
      centerColor: mandala.centerColor,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant SavedMandalaPainter oldDelegate) =>
      oldDelegate.mandala.id != mandala.id;
}

class SavedMakeupPainter extends CustomPainter {
  const SavedMakeupPainter(this.look);

  final SavedMakeupLook look;

  @override
  void paint(Canvas canvas, Size size) {
    MakeupFacePainter(
      lipstick: look.lipstick,
      eyeshadow: look.eyeshadow,
      blush: look.blush,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant SavedMakeupPainter oldDelegate) =>
      oldDelegate.look.id != look.id;
}

class InterestQuizQuestion {
  const InterestQuizQuestion(this.prompt, this.options);

  final String prompt;
  final List<String> options;
}

class InterestQuiz {
  const InterestQuiz({
    required this.hobby,
    required this.icon,
    required this.feedback,
    required this.questions,
  });

  final String hobby;
  final IconData icon;
  final String feedback;
  final List<InterestQuizQuestion> questions;
}

class InterestQuizzes {
  static const dreamRoom = InterestQuiz(
    hobby: 'Dream Room Designer',
    icon: Icons.bed_rounded,
    feedback: 'Your dream room ideas are saved! What a lovely space to imagine.',
    questions: [
      InterestQuizQuestion('Which room design do you like most?', [
        'Cozy reading nook',
        'Modern minimal room',
        'Boho creative studio',
        'Fairytale bedroom',
      ]),
      InterestQuizQuestion('Which layout feels best for your room?', [
        'Soft bed by the window',
        'Desk and craft corner',
        'Open floor with rugs',
        'Loft with hanging lights',
      ]),
      InterestQuizQuestion('Which colour palette do you love?', [
        'Pastel pink and cream',
        'Calm blue and white',
        'Warm peach and gold',
        'Lavender and mint',
      ]),
      InterestQuizQuestion('Which accent colour makes you smile?', [
        'Rose',
        'Sky blue',
        'Sunny yellow',
        'Sage green',
      ]),
      InterestQuizQuestion('Which decorations would you add first?', [
        'String lights and posters',
        'Potted plants',
        'Cushions and cozy blankets',
        'Shelves with keepsakes',
      ]),
      InterestQuizQuestion('How was your room designing experience?', [
        'So fun and easy',
        'Relaxing',
        'Creative and inspiring',
        'I want to design another',
      ]),
    ],
  );

  static const garden = InterestQuiz(
    hobby: 'Garden Creator',
    icon: Icons.local_florist_rounded,
    feedback: 'Your garden favourites are saved! Your garden sounds wonderful.',
    questions: [
      InterestQuizQuestion('Which garden design do you like most?', [
        'Flower cottage garden',
        'Peaceful zen garden',
        'Vegetable and herb patch',
        'Butterfly meadow',
      ]),
      InterestQuizQuestion('Which feature would you build first?', [
        'A winding stone path',
        'A small pond',
        'A cozy garden bench',
        'A raised flower bed',
      ]),
      InterestQuizQuestion('Which colours do you love in a garden?', [
        'Bright pink and yellow',
        'Soft lavender and white',
        'Fresh green and coral',
        'Warm orange and purple',
      ]),
      InterestQuizQuestion('Which flower colour makes you happiest?', [
        'Sunflower yellow',
        'Rose pink',
        'Lavender purple',
        'Daisy white',
      ]),
      InterestQuizQuestion('Which decorations suit your garden?', [
        'Fairy lights',
        'A little birdhouse',
        'Painted stepping stones',
        'Wind chimes',
      ]),
      InterestQuizQuestion('How was your garden creating experience?', [
        'So fun and easy',
        'Calm and soothing',
        'Creative and inspiring',
        'I want to grow more',
      ]),
    ],
  );

  static const cutePet = InterestQuiz(
    hobby: 'Cute Pet Creator',
    icon: Icons.pets_rounded,
    feedback: 'Your cute pet answers are saved! Your pet is full of personality.',
    questions: [
      InterestQuizQuestion('Which pet design do you like most?', [
        'Fluffy kitten',
        'Playful puppy',
        'Tiny bunny',
        'Cuddly hamster',
      ]),
      InterestQuizQuestion('Which look would you give your pet first?', [
        'A cosy little bed',
        'A bow or bandana',
        'A tiny sweater',
        'A sunny play corner',
      ]),
      InterestQuizQuestion('Which fur or feather colours do you love?', [
        'Cream and caramel',
        'Snowy white',
        'Grey and silver',
        'Playful patches',
      ]),
      InterestQuizQuestion('Which eye or accessory colour is your favourite?', [
        'Sparkly blue',
        'Warm brown',
        'Soft green',
        'Rosy pink',
      ]),
      InterestQuizQuestion('Which decorations would you add for your pet?', [
        'Toys and a ball',
        'A name tag',
        'A little garden',
        'A photo wall',
      ]),
      InterestQuizQuestion('How was your pet creating experience?', [
        'So fun and easy',
        'Super cute and relaxing',
        'Creative and inspiring',
        'I want to make another pet',
      ]),
    ],
  );

  static const List<InterestQuiz> all = [dreamRoom, garden, cutePet];
}

class InterestQuizAnswer {
  const InterestQuizAnswer({
    required this.id,
    required this.profileId,
    required this.hobby,
    required this.answers,
    required this.submittedAt,
  });

  final String id;
  final String profileId;
  final String hobby;
  final List<String> answers;
  final DateTime submittedAt;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'hobby': hobby,
    'answers': answers,
    'submittedAt': submittedAt.toIso8601String(),
  });

  factory InterestQuizAnswer.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return InterestQuizAnswer(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      hobby: data['hobby'] as String,
      answers: (data['answers'] as List<dynamic>).cast<String>(),
      submittedAt: DateTime.parse(data['submittedAt'] as String),
    );
  }
}

class InterestQuizStore {
  const InterestQuizStore._();

  static const storageKey = 'hobby_hunt_interest_quiz_answers';

  static Future<List<InterestQuizAnswer>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(InterestQuizAnswer.fromJson)
        .where((answer) => answer.profileId == profileId)
        .toList();
  }

  static Future<InterestQuizAnswer> save({
    required String profileId,
    required String hobby,
    required List<String> answers,
  }) async {
    final answer = InterestQuizAnswer(
      id: '${DateTime.now().microsecondsSinceEpoch}-${hobby.hashCode}',
      profileId: profileId,
      hobby: hobby,
      answers: List<String>.unmodifiable(answers),
      submittedAt: DateTime.now(),
    );
    final preferences = await SharedPreferences.getInstance();
    final records =
        preferences.getStringList(storageKey) ?? const <String>[];
    final updated = <String>[...records, answer.toJson()];
    final saved = await preferences.setStringList(storageKey, updated);
    if (!saved) {
      throw Exception('Local storage did not confirm the quiz save.');
    }
    return answer;
  }
}

class InterestQuizDialog extends StatefulWidget {
  const InterestQuizDialog({required this.quiz, super.key});

  final InterestQuiz quiz;

  @override
  State<InterestQuizDialog> createState() => _InterestQuizDialogState();
}

class _InterestQuizDialogState extends State<InterestQuizDialog> {
  late List<String?> _answers;

  @override
  void initState() {
    super.initState();
    _answers = List<String?>.filled(widget.quiz.questions.length, null);
  }

  @override
  Widget build(BuildContext context) {
    final allAnswered = _answers.every((answer) => answer != null);
    return AlertDialog(
      icon: Icon(widget.quiz.icon),
      title: Text('${widget.quiz.hobby} quiz'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < widget.quiz.questions.length; i++) ...[
                Text(
                  '${i + 1}. ${widget.quiz.questions[i].prompt}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final option in widget.quiz.questions[i].options)
                      ChoiceChip(
                        label: Text(option),
                        selected: _answers[i] == option,
                        onSelected: (_) =>
                            setState(() => _answers[i] = option),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Skip for now'),
        ),
        FilledButton(
          onPressed: allAnswered
              ? () => Navigator.pop(context, _answers.cast<String>())
              : null,
          child: const Text('Submit quiz'),
        ),
      ],
    );
  }
}

class InterestQuizFeedbackDialog extends StatelessWidget {
  const InterestQuizFeedbackDialog({
    required this.quiz,
    required this.answers,
    super.key,
  });

  final InterestQuiz quiz;
  final List<String> answers;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.favorite_rounded),
      title: const Text('Activity Completed'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(quiz.feedback),
          const SizedBox(height: 8),
          Text(
            'You picked "${answers.first}" and "${answers.last}". '
            'Your ${answers.length} answers are saved safely in your profile.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}

class ScenePlacement {
  const ScenePlacement({
    required this.label,
    required this.colorValue,
    required this.dx,
    required this.dy,
  });

  final String label;
  final int colorValue;
  final double dx;
  final double dy;

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
    'label': label,
    'color': colorValue,
    'dx': dx,
    'dy': dy,
  };

  factory ScenePlacement.fromJson(Map<String, dynamic> data) =>
      ScenePlacement(
        label: data['label'] as String,
        colorValue: data['color'] as int,
        dx: (data['dx'] as num).toDouble(),
        dy: (data['dy'] as num).toDouble(),
      );
}

class SavedScene {
  const SavedScene({
    required this.id,
    required this.profileId,
    required this.hobby,
    required this.savedAt,
    required this.placements,
    this.quizAnswers = const [],
  });

  final String id;
  final String profileId;
  final String hobby;
  final DateTime savedAt;
  final List<ScenePlacement> placements;
  final List<String> quizAnswers;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'hobby': hobby,
    'savedAt': savedAt.toIso8601String(),
    'placements': [for (final item in placements) item.toJson()],
    'quizAnswers': quizAnswers,
  });

  factory SavedScene.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return SavedScene(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      hobby: data['hobby'] as String,
      savedAt: DateTime.parse(data['savedAt'] as String),
      placements: [
        for (final item in data['placements'] as List<dynamic>)
          ScenePlacement.fromJson(item as Map<String, dynamic>),
      ],
      quizAnswers: (data['quizAnswers'] as List<dynamic>? ?? const [])
          .cast<String>(),
    );
  }
}

class SceneGalleryStore {
  const SceneGalleryStore._();

  static const storageKey = 'hobby_hunt.saved_scenes';

  static Future<List<SavedScene>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(SavedScene.fromJson)
        .where((scene) => scene.profileId == profileId)
        .toList();
  }

  static Future<SavedScene> save({
    required String profileId,
    required String hobby,
    required List<ScenePlacement> placements,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final savedAt = DateTime.now();
    final scene = SavedScene(
      id: '${savedAt.microsecondsSinceEpoch}-${records.length}',
      profileId: profileId,
      hobby: hobby,
      savedAt: savedAt,
      placements: List<ScenePlacement>.unmodifiable(placements),
    );
    records.add(scene.toJson());
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the save.');
    }
    return scene;
  }

  static Future<SavedScene> saveQuizAnswers({
    required String profileId,
    required String sceneId,
    required List<String> answers,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final index = records.indexWhere((encoded) {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      return data['id'] == sceneId &&
          (data['profileId'] as String? ?? ProfileStore.defaultProfileId) ==
              profileId;
    });
    if (index < 0) {
      throw StateError('The saved creation could not be found.');
    }
    final original = SavedScene.fromJson(records[index]);
    final updated = SavedScene(
      id: original.id,
      profileId: original.profileId,
      hobby: original.hobby,
      savedAt: original.savedAt,
      placements: original.placements,
      quizAnswers: answers,
    );
    records[index] = updated.toJson();
    final saved = await preferences.setStringList(storageKey, records);
    if (!saved) {
      throw Exception('Local storage did not confirm the quiz save.');
    }
    return updated;
  }
}

class ScenePainter extends CustomPainter {
  const ScenePainter({
    required this.hobby,
    required this.placements,
    this.showGuides = false,
  });

  final String hobby;
  final List<ScenePlacement> placements;
  final bool showGuides;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = hobby == 'Garden Creator'
        ? const Color(0xFFE8F6EE)
        : hobby == 'Cute Pet Creator'
        ? const Color(0xFFFFF1F6)
        : const Color(0xFFFFF7EC);
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);

    if (hobby == 'Dream Room Designer') {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.74, size.width, size.height * 0.26),
        Paint()..color = const Color(0xFFE7D4BE),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.1,
            size.height * 0.14,
            size.width * 0.28,
            size.height * 0.28,
          ),
          const Radius.circular(12),
        ),
        Paint()..color = const Color(0xFFCFE9F5),
      );
    } else if (hobby == 'Garden Creator') {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
        Paint()..color = const Color(0xFFCDE9C5),
      );
    } else {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, size.height * 0.78),
          width: size.width * 0.62,
          height: size.height * 0.22,
        ),
        Paint()..color = const Color(0xFFFFE0E9),
      );
    }

    if (showGuides) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(18),
        ),
        Paint()
          ..color = const Color(0xFFD8CBE2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    for (final placement in placements) {
      final center = Offset(
        placement.dx * size.width,
        placement.dy * size.height,
      );
      final radius = size.shortestSide * 0.075;
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = placement.color,
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ScenePainter oldDelegate) =>
      oldDelegate.hobby != hobby ||
      oldDelegate.showGuides != showGuides ||
      oldDelegate.placements.length != placements.length;
}

class SavedScenePainter extends CustomPainter {
  const SavedScenePainter(this.scene);

  final SavedScene scene;

  @override
  void paint(Canvas canvas, Size size) =>
      ScenePainter(hobby: scene.hobby, placements: scene.placements)
          .paint(canvas, size);

  @override
  bool shouldRepaint(covariant SavedScenePainter oldDelegate) =>
      oldDelegate.scene.id != scene.id;
}

class HobbyInfo {
  const HobbyInfo({
    required this.name,
    required this.tagline,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.actionLabel,
  });

  final String name;
  final String tagline;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String actionLabel;
}

class HobbyCatalog {
  static const all = <HobbyInfo>[
    HobbyInfo(
      name: 'Drawing',
      tagline: 'Sketch, doodle, and see where your ideas go.',
      icon: Icons.brush_rounded,
      color: Color(0xFFF0E8FF),
      iconColor: Color(0xFF7850B4),
      actionLabel: 'Start drawing',
    ),
    HobbyInfo(
      name: 'Mandala Art',
      tagline: 'Make calming patterns, one shape at a time.',
      icon: Icons.blur_circular_rounded,
      color: Color(0xFFFFEDE8),
      iconColor: Color(0xFFBD6652),
      actionLabel: 'Color a mandala',
    ),
    HobbyInfo(
      name: 'Makeup Artist',
      tagline: 'Play with colors and create a look.',
      icon: Icons.face_retouching_natural_rounded,
      color: Color(0xFFE5F4F0),
      iconColor: Color(0xFF347F6D),
      actionLabel: 'Try a look',
    ),
    HobbyInfo(
      name: 'Dream Room Designer',
      tagline: 'Design a cosy room with colours and decorations.',
      icon: Icons.bed_rounded,
      color: Color(0xFFFFF3E0),
      iconColor: Color(0xFFB5733B),
      actionLabel: 'Design a room',
    ),
    HobbyInfo(
      name: 'Garden Creator',
      tagline: 'Grow a bright garden with flowers and decor.',
      icon: Icons.local_florist_rounded,
      color: Color(0xFFE8F6EE),
      iconColor: Color(0xFF3E8A5B),
      actionLabel: 'Create a garden',
    ),
    HobbyInfo(
      name: 'Cute Pet Creator',
      tagline: 'Make an adorable pet with playful details.',
      icon: Icons.pets_rounded,
      color: Color(0xFFFFF1F6),
      iconColor: Color(0xFFC05E8C),
      actionLabel: 'Create a pet',
    ),
  ];

  static HobbyInfo byName(String name) => all.firstWhere(
    (hobby) => hobby.name == name,
    orElse: () => all.first,
  );
}

class HobbyChallenge {
  const HobbyChallenge(this.title, this.hint);

  final String title;
  final String hint;
}

class HobbyStarterList {
  const HobbyStarterList({
    required this.hobby,
    required this.supplies,
    required this.steps,
    required this.estimatedCost,
  });

  final String hobby;
  final List<String> supplies;
  final List<String> steps;
  final String estimatedCost;
}

class HobbyChallenges {
  static const sevenDay = <String, List<HobbyChallenge>>{
    'Drawing': [
      HobbyChallenge('Starry night sky', 'Draw a moon and a few bright stars.'),
      HobbyChallenge('Happy little house', 'Add a door, window, and garden.'),
      HobbyChallenge('Favourite flower', 'Try petals in two different colours.'),
      HobbyChallenge('Friendly monster', 'Use silly shapes and big eyes.'),
      HobbyChallenge('Cosy cup of tea', 'Add steam swirls and tiny hearts.'),
      HobbyChallenge('My dream pet', 'Give it a collar, toy, and name.'),
      HobbyChallenge('Free drawing day', 'Draw anything you love most.'),
    ],
    'Mandala Art': [
      HobbyChallenge('Sunny centre', 'Start with a warm yellow centre.'),
      HobbyChallenge('Petal rings', 'Colour every second petal the same.'),
      HobbyChallenge('Cool blues', 'Use blue and lavender for calm rings.'),
      HobbyChallenge('Rose glow', 'Fill the centre with soft pink.'),
      HobbyChallenge('Alternating dots', 'Repeat two colours around the edge.'),
      HobbyChallenge('Rainbow petals', 'Give each ring a different colour.'),
      HobbyChallenge('My own mandala', 'Choose any design and colours you like.'),
    ],
    'Makeup Artist': [
      HobbyChallenge('Soft rose glow', 'Try a rose lipstick with light blush.'),
      HobbyChallenge('Peach sunset', 'Pair peach lips with warm eyeshadow.'),
      HobbyChallenge('Berry bold', 'Use a plum or berry lipstick.'),
      HobbyChallenge('Dreamy eyes', 'Focus on shimmery eyeshadow shades.'),
      HobbyChallenge('Rosy cheeks', 'Blend a natural blush with soft lips.'),
      HobbyChallenge('Golden hour', 'Mix gold eyeshadow with coral lips.'),
      HobbyChallenge('My signature look', 'Create a look that feels like you.'),
    ],
    'Dream Room Designer': [
      HobbyChallenge('Reading corner', 'Place a cushion, lamp, and poster.'),
      HobbyChallenge('Plant paradise', 'Add three plants and a sunny rug.'),
      HobbyChallenge('Cosy lights', 'Decorate with string lights and cushions.'),
      HobbyChallenge('Art studio', 'Add a poster, lamp, and creative corner.'),
      HobbyChallenge('Warm peach room', 'Use peach and cream decorations.'),
      HobbyChallenge('Calm blue room', 'Try sky and lavender accents.'),
      HobbyChallenge('My dream room', 'Design the room of your imagination.'),
    ],
    'Garden Creator': [
      HobbyChallenge('Flower bed', 'Plant bright flowers in a row.'),
      HobbyChallenge('Little fountain', 'Add a fountain and path stones.'),
      HobbyChallenge('Birdhouse garden', 'Place a birdhouse and a bush.'),
      HobbyChallenge('Lantern path', 'Line a path with lanterns.'),
      HobbyChallenge('Pastel blooms', 'Use pink, lavender, and mint flowers.'),
      HobbyChallenge('Sunny meadow', 'Fill the garden with golden flowers.'),
      HobbyChallenge('My own garden', 'Mix all your favourite decorations.'),
    ],
    'Cute Pet Creator': [
      HobbyChallenge('Fluffy kitten', 'Give your kitten a bow and a toy.'),
      HobbyChallenge('Playful puppy', 'Add a ball and a cosy bed.'),
      HobbyChallenge('Tiny bunny', 'Use cream fur and a little treat.'),
      HobbyChallenge('Cuddly hamster', 'Add a bed, star, and tiny toy.'),
      HobbyChallenge('Rainbow pet', 'Try lavender and sky accessories.'),
      HobbyChallenge('Party pet', 'Decorate with bows and sparkly stars.'),
      HobbyChallenge('My dream pet', 'Create the cutest pet you can imagine.'),
    ],
  };

  static const starters = <String, HobbyStarterList>{
    'Drawing': HobbyStarterList(
      hobby: 'Drawing',
      supplies: [
        'Pencil — Rs 10',
        'Eraser — Rs 5',
        'Sharpener — Rs 5',
        'Colour pencils (12 shades) — Rs 60',
        'A4 drawing paper — Rs 5',
      ],
      estimatedCost: 'Rs 85',
      steps: [
        'Pick a colour and brush size.',
        'Draw a simple shape first.',
        'Add small details and shading.',
        'Save your drawing, then take the Drawing quiz.',
      ],
    ),
    'Mandala Art': HobbyStarterList(
      hobby: 'Mandala Art',
      supplies: [
        'Mandala pattern sheet — Rs 10',
        'Fine liner pen — Rs 20',
        'Colour gel pens (set) — Rs 80',
        'Pastel colours — Rs 50',
        'A4 paper — Rs 5',
      ],
      estimatedCost: 'Rs 165',
      steps: [
        'Choose a pattern such as Lotus or Daisy.',
        'Tap petals to colour them.',
        'Change the centre colour to finish.',
        'Save your mandala, then take the Mandala Art quiz.',
      ],
    ),
    'Makeup Artist': HobbyStarterList(
      hobby: 'Makeup Artist',
      supplies: [
        'Lipstick — Rs 120',
        'Eyeshadow palette — Rs 180',
        'Blush — Rs 100',
        'Makeup brush — Rs 60',
        'Face template sheet — Rs 10',
      ],
      estimatedCost: 'Rs 470',
      steps: [
        'Pick a lipstick shade.',
        'Add eyeshadow and blush.',
        'Try a second look with different colours.',
        'Save your look, then take the Makeup Artist quiz.',
      ],
    ),
    'Dream Room Designer': HobbyStarterList(
      hobby: 'Dream Room Designer',
      supplies: [
        'Cushion — Rs 150',
        'Table lamp — Rs 250',
        'Plant pot — Rs 120',
        'Poster — Rs 60',
        'String lights — Rs 180',
      ],
      estimatedCost: 'Rs 760',
      steps: [
        'Choose a decoration and colour.',
        'Tap the room canvas to place it.',
        'Add a few more decorations.',
        'Save your room, then take the Dream Room Designer quiz.',
      ],
    ),
    'Garden Creator': HobbyStarterList(
      hobby: 'Garden Creator',
      supplies: [
        'Flower seeds — Rs 40',
        'Small bush — Rs 80',
        'Path stones — Rs 100',
        'Birdhouse — Rs 250',
        'Garden lantern — Rs 180',
      ],
      estimatedCost: 'Rs 650',
      steps: [
        'Pick a flower or garden feature.',
        'Tap the garden canvas to place it.',
        'Add colours and decorations.',
        'Save your garden, then take the Garden Creator quiz.',
      ],
    ),
    'Cute Pet Creator': HobbyStarterList(
      hobby: 'Cute Pet Creator',
      supplies: [
        'Soft toy — Rs 120',
        'Bow or bandana — Rs 50',
        'Cosy pet bed — Rs 250',
        'Treat pack — Rs 60',
        'Play ball — Rs 40',
      ],
      estimatedCost: 'Rs 520',
      steps: [
        'Choose a decoration and colour.',
        'Tap the pet canvas to place it.',
        'Give your pet a playful look.',
        'Save your pet, then take the Cute Pet Creator quiz.',
      ],
    ),
  };

  static List<HobbyChallenge> forHobby(String hobby) =>
      sevenDay[hobby] ?? sevenDay.values.first;

  static HobbyStarterList starterFor(String hobby) =>
      starters[hobby] ?? starters.values.first;
}

class SevenDayChallengeStore {
  const SevenDayChallengeStore._();

  static const progressKey = 'hobby_hunt_seven_day_challenges';
  static const startKey = 'hobby_hunt_seven_day_challenge_start';

  static Future<DateTime> startDate() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(startKey);
    if (stored != null) return DateTime.parse(stored);
    final now = DateTime.now();
    await preferences.setString(startKey, now.toIso8601String());
    return now;
  }

  static Future<int> currentDay() async {
    final start = (await startDate()).toDateOnly();
    final today = DateTime.now().toDateOnly();
    return (today.difference(start).inDays.abs() % 7) + 1;
  }

  static Future<Map<String, Set<int>>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(progressKey);
    final result = <String, Set<int>>{};
    if (encoded == null) return result;
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    final profileData = data[profileId] as Map<String, dynamic>?;
    if (profileData == null) return result;
    for (final entry in profileData.entries) {
      result[entry.key] = (entry.value as List<dynamic>)
          .map((day) => (day as num).toInt())
          .toSet();
    }
    return result;
  }

  static Future<void> setDay({
    required String profileId,
    required String hobby,
    required int day,
    required bool completed,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(progressKey);
    final data = encoded == null
        ? <String, dynamic>{}
        : jsonDecode(encoded) as Map<String, dynamic>;
    final profileData =
        (data[profileId] as Map<String, dynamic>? ?? <String, dynamic>{});
    final days = (profileData[hobby] as List<dynamic>? ?? <int>[])
        .map((value) => (value as num).toInt())
        .toSet();
    if (completed) {
      days.add(day);
    } else {
      days.remove(day);
    }
    profileData[hobby] = days.toList()..sort();
    data[profileId] = profileData;
    await preferences.setString(progressKey, jsonEncode(data));
  }

  static Future<void> complete({
    required String profileId,
    required String hobby,
    required int day,
  }) =>
      setDay(profileId: profileId, hobby: hobby, day: day, completed: true);

  static Future<void> completeToday({
    required String profileId,
    required String hobby,
  }) async {
    final day = await currentDay();
    await complete(profileId: profileId, hobby: hobby, day: day);
  }
}

extension on DateTime {
  DateTime toDateOnly() => DateTime(year, month, day);
}

Future<void> openHobbyActivity(
  BuildContext context, {
  required UserProfile profile,
  required String hobby,
}) async {
  if (!HobbyCatalog.all.any((item) => item.name == hobby)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$hobby studio is coming soon!')),
    );
    return;
  }
  try {
    if (hobby == 'Dream Room Designer' ||
        hobby == 'Garden Creator' ||
        hobby == 'Cute Pet Creator') {
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              SceneCreatorPage(profile: profile, hobby: hobby),
        ),
      );
      return;
    }
    final moodSession = await _startMoodSession(
      context,
      profile: profile,
      activity: hobby,
    );
    if (!context.mounted || moodSession == null) return;
    final Widget page = switch (hobby) {
      'Drawing' => DrawingStudioPage(
        profile: profile,
        moodSession: moodSession,
      ),
      'Mandala Art' => MandalaArtPage(
        profile: profile,
        moodSession: moodSession,
      ),
      _ => MakeupArtistPage(
        profile: profile,
        moodSession: moodSession,
      ),
    };
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => page),
    );
  } on Exception catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not start this activity: $error')),
    );
  }
}

class HobbyQuizAttempt {
  const HobbyQuizAttempt({
    required this.id,
    required this.profileId,
    required this.hobby,
    required this.answers,
    required this.submittedAt,
  });

  final String id;
  final String profileId;
  final String hobby;
  final List<String> answers;
  final DateTime submittedAt;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'hobby': hobby,
    'answers': answers,
    'submittedAt': submittedAt.toIso8601String(),
  });

  factory HobbyQuizAttempt.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return HobbyQuizAttempt(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      hobby: data['hobby'] as String,
      answers: (data['answers'] as List<dynamic>).cast<String>(),
      submittedAt: DateTime.parse(data['submittedAt'] as String),
    );
  }
}

class HobbyQuizAttemptStore {
  const HobbyQuizAttemptStore._();

  static const storageKey = 'hobby_hunt_hobby_quiz_attempts';

  static Future<List<HobbyQuizAttempt>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    return records
        .map(HobbyQuizAttempt.fromJson)
        .where((attempt) => attempt.profileId == profileId)
        .toList();
  }

  static Future<HobbyQuizAttempt> save({
    required String profileId,
    required String hobby,
    required List<String> answers,
  }) async {
    final attempt = HobbyQuizAttempt(
      id: '${DateTime.now().microsecondsSinceEpoch}-${hobby.hashCode}',
      profileId: profileId,
      hobby: hobby,
      answers: List<String>.unmodifiable(answers),
      submittedAt: DateTime.now(),
    );
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    final saved = await preferences.setStringList(
      storageKey,
      [...records, attempt.toJson()],
    );
    if (!saved) {
      throw Exception('Local storage did not confirm the quiz save.');
    }
    return attempt;
  }
}

class ClassicQuizzes {
  static const drawing = InterestQuiz(
    hobby: 'Drawing',
    icon: Icons.brush_rounded,
    feedback: 'Your drawing answers are saved! Keep sketching what you love.',
    questions: [
      InterestQuizQuestion('Which drawing style do you enjoy most?', [
        'Cozy doodles',
        'Realistic sketches',
        'Bold line art',
        'Playful cartoons',
      ]),
      InterestQuizQuestion('What do you like to draw first?', [
        'Stars and skies',
        'Flowers and plants',
        'Faces and characters',
        'Homes and places',
      ]),
      InterestQuizQuestion('Which colours do you reach for?', [
        'Soft pastels',
        'Bright rainbow',
        'Calm blues',
        'Warm earth tones',
      ]),
      InterestQuizQuestion('Which pencil or tool feels best?', [
        'Fine pencil',
        'Soft brush',
        'Chunky marker',
        'Gentle eraser',
      ]),
      InterestQuizQuestion('Which little details make a drawing special?', [
        'Sparkles and dots',
        'Pattern borders',
        'Soft shading',
        'Tiny labels',
      ]),
      InterestQuizQuestion('How was your drawing experience?', [
        'So fun and easy',
        'Calm and focused',
        'Creative and inspiring',
        'I want to draw more',
      ]),
    ],
  );

  static const mandala = InterestQuiz(
    hobby: 'Mandala Art',
    icon: Icons.blur_circular_rounded,
    feedback: 'Your mandala answers are saved! Your patterns sound beautiful.',
    questions: [
      InterestQuizQuestion('Which mandala design do you love most?', [
        'Lotus',
        'Daisy',
        'Starburst',
        'Sunflower',
      ]),
      InterestQuizQuestion('Which pattern shape feels most relaxing?', [
        'Soft rounded petals',
        'Sharp star points',
        'Layered rings',
        'Tiny repeated dots',
      ]),
      InterestQuizQuestion('Which colour palette calms you?', [
        'Pink and coral',
        'Blue and lavender',
        'Gold and cream',
        'Green and mint',
      ]),
      InterestQuizQuestion('Which centre colour stands out best?', [
        'Sunny amber',
        'Rose pink',
        'Ocean blue',
        'Leaf green',
      ]),
      InterestQuizQuestion('Which decorations would you add?', [
        'Petite dots',
        'Gentle outlines',
        'Bright centre rings',
        'Soft shimmer accents',
      ]),
      InterestQuizQuestion('How was your mandala experience?', [
        'Very relaxing',
        'So fun and easy',
        'Creative and inspiring',
        'I want to color another',
      ]),
    ],
  );

  static const makeup = InterestQuiz(
    hobby: 'Makeup Artist',
    icon: Icons.face_retouching_natural_rounded,
    feedback: 'Your makeup answers are saved! Your looks sound lovely.',
    questions: [
      InterestQuizQuestion('Which makeup look do you prefer?', [
        'Soft everyday glow',
        'Bold lipstick look',
        'Dreamy eyeshadow',
        'Rosy natural blush',
      ]),
      InterestQuizQuestion('Which product do you enjoy first?', [
        'Lipstick',
        'Eyeshadow',
        'Blush',
        'All three together',
      ]),
      InterestQuizQuestion('Which colours make you smile?', [
        'Rose and peach',
        'Plum and berry',
        'Golden and warm',
        'Soft lavender',
      ]),
      InterestQuizQuestion('Which lipstick shade is your favourite?', [
        'Soft Rose',
        'Coral Pop',
        'Plum Velvet',
        'Berry Shine',
      ]),
      InterestQuizQuestion('Which finishing touches do you like?', [
        'Shimmery eyes',
        'Rosy cheeks',
        'Bright lips',
        'Gentle blending',
      ]),
      InterestQuizQuestion('How was your makeup experience?', [
        'So fun and easy',
        'Creative and inspiring',
        'Relaxing',
        'I want to try another look',
      ]),
    ],
  );

  static const List<InterestQuiz> all = [drawing, mandala, makeup];
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.profileId,
    required this.title,
    required this.note,
    required this.mood,
    required this.createdAt,
  });

  final String id;
  final String profileId;
  final String title;
  final String note;
  final String mood;
  final DateTime createdAt;

  String toJson() => jsonEncode({
    'id': id,
    'profileId': profileId,
    'title': title,
    'note': note,
    'mood': mood,
    'createdAt': createdAt.toIso8601String(),
  });

  factory JournalEntry.fromJson(String encoded) {
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return JournalEntry(
      id: data['id'] as String,
      profileId: data['profileId'] as String? ?? ProfileStore.defaultProfileId,
      title: data['title'] as String,
      note: data['note'] as String,
      mood: data['mood'] as String? ?? 'Happy',
      createdAt: DateTime.parse(data['createdAt'] as String),
    );
  }
}

class JournalStore {
  const JournalStore._();

  static const storageKey = 'hobby_hunt_journal_entries';

  static Future<List<JournalEntry>> load({
    String profileId = ProfileStore.defaultProfileId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? const <String>[];
    final entries = records
        .map(JournalEntry.fromJson)
        .where((entry) => entry.profileId == profileId)
        .toList();
    entries.sort((first, second) =>
        second.createdAt.compareTo(first.createdAt));
    return entries;
  }

  static Future<JournalEntry> save({
    required String profileId,
    required String title,
    required String note,
    required String mood,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(storageKey) ?? <String>[];
    final now = DateTime.now();
    final entry = JournalEntry(
      id: '${now.microsecondsSinceEpoch}-${records.length}',
      profileId: profileId,
      title: title.trim(),
      note: note.trim(),
      mood: mood,
      createdAt: now,
    );
    final saved = await preferences.setStringList(
      storageKey,
      [...records, entry.toJson()],
    );
    if (!saved) {
      throw Exception('Local storage did not confirm the journal save.');
    }
    return entry;
  }
}

Future<void> openHobbyQuiz(
  BuildContext context, {
  required UserProfile profile,
  required InterestQuiz quiz,
  String? sceneId,
}) async {
  final answers = await showDialog<List<String>>(
    context: context,
    builder: (context) => InterestQuizDialog(quiz: quiz),
  );
  if (answers == null || !context.mounted) return;
  try {
    if (ClassicQuizzes.all.any((item) => item.hobby == quiz.hobby)) {
      await HobbyQuizAttemptStore.save(
        profileId: profile.id,
        hobby: quiz.hobby,
        answers: answers,
      );
    } else {
      await InterestQuizStore.save(
        profileId: profile.id,
        hobby: quiz.hobby,
        answers: answers,
      );
    }
    if (sceneId != null) {
      await SceneGalleryStore.saveQuizAnswers(
        profileId: profile.id,
        sceneId: sceneId,
        answers: answers,
      );
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => InterestQuizFeedbackDialog(
        quiz: quiz,
        answers: answers,
      ),
    );
  } on Exception catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save quiz answers: $error')),
    );
  }
}

const sceneDecorations = <String, List<String>>{
  'Dream Room Designer': [
    'Cushion',
    'Lamp',
    'Plant',
    'Poster',
    'Rug',
    'String light',
  ],
  'Garden Creator': [
    'Flower',
    'Bush',
    'Fountain',
    'Birdhouse',
    'Lantern',
    'Path stone',
  ],
  'Cute Pet Creator': [
    'Toy',
    'Bow',
    'Bed',
    'Treat',
    'Ball',
    'Star',
  ],
};

const scenePalette = <String, Color>{
  'Rose': Color(0xFFE58AA6),
  'Lavender': Color(0xFFB39DDB),
  'Sky': Color(0xFF8CC7EA),
  'Mint': Color(0xFF8FD4B3),
  'Sunny': Color(0xFFF4C95D),
  'Peach': Color(0xFFF3A97C),
  'Cream': Color(0xFFF3E5C8),
  'Cocoa': Color(0xFFA57A5B),
};

class SceneCreatorPage extends StatefulWidget {
  const SceneCreatorPage({
    required this.profile,
    required this.hobby,
    super.key,
  });

  final UserProfile profile;
  final String hobby;

  @override
  State<SceneCreatorPage> createState() => _SceneCreatorPageState();
}

class _SceneCreatorPageState extends State<SceneCreatorPage> {
  List<ScenePlacement> _placements = const [];
  String? _selectedDecoration;
  String _selectedColorName = 'Rose';
  bool _isSaving = false;

  List<String> get _decorations =>
      sceneDecorations[widget.hobby] ?? sceneDecorations.values.first;

  String get _shortLabel => widget.hobby == 'Dream Room Designer'
      ? 'room'
      : widget.hobby == 'Garden Creator'
      ? 'garden'
      : 'pet';

  InterestQuiz get _quiz => InterestQuizzes.all.firstWhere(
    (quiz) => quiz.hobby == widget.hobby,
    orElse: () => InterestQuizzes.dreamRoom,
  );

  @override
  void initState() {
    super.initState();
    _selectedDecoration = _decorations.first;
  }

  void _startNew() {
    setState(() => _placements = const []);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Started a new $_shortLabel. Saved ${_shortLabel}s stay in My Gallery.',
        ),
      ),
    );
  }

  void _place(Offset localPosition, Size size) {
    final decoration = _selectedDecoration ?? _decorations.first;
    setState(() {
      _placements = [
        ..._placements,
        ScenePlacement(
          label: decoration,
          colorValue: scenePalette[_selectedColorName]!.toARGB32(),
          dx: (localPosition.dx / size.width).clamp(0.05, 0.95),
          dy: (localPosition.dy / size.height).clamp(0.05, 0.95),
        ),
      ];
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final scene = await SceneGalleryStore.save(
        profileId: widget.profile.id,
        hobby: widget.hobby,
        placements: _placements,
      );
      await SevenDayChallengeStore.completeToday(
        profileId: widget.profile.id,
        hobby: widget.hobby,
      );
      if (!mounted) return;
      await openHobbyQuiz(
        context,
        profile: widget.profile,
        quiz: _quiz,
        sceneId: scene.id,
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save $_shortLabel: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(widget.hobby),
        actions: [
          IconButton(
            tooltip: 'My Gallery',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) =>
                    MyGalleryPage(profile: widget.profile),
              ),
            ),
            icon: const Icon(Icons.collections_bookmark_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose a decoration and colour, then tap the canvas to '
                    'place it. Save your $_shortLabel, then complete the quiz.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final option in _decorations)
                        ChoiceChip(
                          label: Text(option),
                          selected: _selectedDecoration == option,
                          onSelected: (_) => setState(
                            () => _selectedDecoration = option,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final entry in scenePalette.entries)
                        Tooltip(
                          message: entry.key,
                          child: ChoiceChip(
                            label: Text(entry.key),
                            selected: _selectedColorName == entry.key,
                            onSelected: (_) => setState(
                              () => _selectedColorName = entry.key,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 820;
                      final canvas = GestureDetector(
                        onTapUp: (details) {
                          final box = context.findRenderObject() as RenderBox?;
                          if (box != null) {
                            _place(details.localPosition, box.size);
                          }
                        },
                        child: Container(
                          key: const ValueKey('scene-canvas'),
                          height: wide ? 420 : 320,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: CustomPaint(
                              painter: ScenePainter(
                                hobby: widget.hobby,
                                placements: _placements,
                                showGuides: true,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      );
                      final actions = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton.icon(
                            onPressed: _isSaving || _placements.isEmpty
                                ? null
                                : _save,
                            icon: const Icon(Icons.save_rounded),
                            label: Text('Save $_shortLabel'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _startNew,
                            icon: const Icon(Icons.add_rounded),
                            label: Text('Start new $_shortLabel'),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonal(
                            onPressed: () => openHobbyQuiz(
                              context,
                              profile: widget.profile,
                              quiz: _quiz,
                            ),
                            child: Text('Take $_shortLabel quiz'),
                          ),
                        ],
                      );
                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: canvas),
                            const SizedBox(width: 14),
                            SizedBox(
                              width: 220,
                              height: 420,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  actions,
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Your past creations',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: PreviousArtworkPanel(
                                      profileId: widget.profile.id,
                                      type: GalleryArtworkType.scene,
                                      horizontal: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          canvas,
                          const SizedBox(height: 14),
                          actions,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${_placements.length} decoration${_placements.length == 1 ? '' : 's'} placed',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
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

class JournalPage extends StatefulWidget {
  const JournalPage({required this.profile, super.key});

  final UserProfile profile;

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  String _mood = 'Happy';
  late Future<List<JournalEntry>> _entries;

  static const moods = ['Happy', 'Calm', 'Normal', 'Bored', 'Tired'];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _entries = JournalStore.load(profileId: widget.profile.id);
    });
  }

  Future<void> _saveEntry() async {
    if (_noteController.text.trim().isEmpty) return;
    try {
      await JournalStore.save(
        profileId: widget.profile.id,
        title: _titleController.text.trim().isEmpty
            ? 'My creativity note'
            : _titleController.text.trim(),
        note: _noteController.text,
        mood: _mood,
      );
      if (!mounted) return;
      _titleController.clear();
      _noteController.clear();
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Journal entry saved safely.')),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save journal entry: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Journal'),
        actions: [
          IconButton(
            tooltip: 'Refresh journal',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: FutureBuilder<List<JournalEntry>>(
              future: _entries,
              builder: (context, snapshot) {
                final entries = snapshot.data ?? const <JournalEntry>[];
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      key: const ValueKey('journal-entry-card'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Write a new entry',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              key: const ValueKey('journal-title'),
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText: 'Title',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              key: const ValueKey('journal-note'),
                              controller: _noteController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'What did you make or feel?',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final mood in moods)
                                  ChoiceChip(
                                    label: Text(mood),
                                    selected: _mood == mood,
                                    onSelected: (_) =>
                                        setState(() => _mood = mood),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              key: const ValueKey('journal-save-button'),
                              onPressed: _saveEntry,
                              icon: const Icon(Icons.save_rounded),
                              label: const Text('Save entry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your journal (${entries.length})',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          key: ValueKey('journal-entry-${entry.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                    Chip(label: Text(entry.mood)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(entry.note),
                                const SizedBox(height: 6),
                                Text(
                                  '${entry.createdAt.year}-'
                                  '${entry.createdAt.month.toString().padLeft(2, '0')}-'
                                  '${entry.createdAt.day.toString().padLeft(2, '0')}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class HobbiesPage extends StatelessWidget {
  const HobbiesPage({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width >= 980
        ? 300.0
        : width >= 680
        ? (width - 72) / 2
        : width - 40;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Hobbies'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pick a hobby to create, save, quiz, and track progress.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final hobby in HobbyCatalog.all)
                        SizedBox(
                          width: cardWidth,
                          child: HobbyActivityCard(
                            key: ValueKey('starter-${hobby.name}'),
                            title: hobby.name,
                            subtitle: hobby.tagline,
                            icon: hobby.icon,
                            color: hobby.color,
                            iconColor: hobby.iconColor,
                            actionLabel: '7-day challenge & starter list',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => HobbyDetailPage(
                                  profile: profile,
                                  hobby: hobby,
                                ),
                              ),
                            ),
                          ),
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

class HobbyDetailPage extends StatefulWidget {
  const HobbyDetailPage({
    required this.profile,
    required this.hobby,
    super.key,
  });

  final UserProfile profile;
  final HobbyInfo hobby;

  @override
  State<HobbyDetailPage> createState() => _HobbyDetailPageState();
}

class _HobbyDetailPageState extends State<HobbyDetailPage> {
  late Future<Map<String, Set<int>>> _challengeProgress;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _challengeProgress = SevenDayChallengeStore.load(
        profileId: widget.profile.id,
      );
    });
  }

  Future<void> _toggleDay(int day, bool? value) async {
    await SevenDayChallengeStore.setDay(
      profileId: widget.profile.id,
      hobby: widget.hobby.name,
      day: day,
      completed: value ?? false,
    );
    if (mounted) _reload();
  }

  Future<void> _startActivity(BuildContext context) async {
    await openHobbyActivity(
      context,
      profile: widget.profile,
      hobby: widget.hobby.name,
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final hobby = widget.hobby;
    final quiz = HobbyQuizzes.byHobby(hobby.name);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(hobby.name),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Container(
                  key: const ValueKey('hobby-detail-card'),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: hobby.color,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(hobby.icon, size: 42, color: hobby.iconColor),
                      const SizedBox(height: 12),
                      Text(
                        hobby.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(hobby.tagline),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  key: const ValueKey('seven-day-plan-card'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FutureBuilder<Map<String, Set<int>>>(
                      future: _challengeProgress,
                      builder: (context, snapshot) {
                        final completed =
                            snapshot.data?[hobby.name] ?? const <int>{};
                        final challenges =
                            HobbyChallenges.forHobby(hobby.name);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${hobby.name} 7-day challenge '
                              '(${completed.length}/7 done)',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tick the box for each day you complete.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            for (var i = 0; i < challenges.length; i++)
                              CheckboxListTile(
                                key: ValueKey(
                                  'challenge-${hobby.name}-day-${i + 1}',
                                ),
                                contentPadding: EdgeInsets.zero,
                                value: completed.contains(i + 1),
                                onChanged: (value) =>
                                    _toggleDay(i + 1, value),
                                title: Text(
                                  'Day ${i + 1}: ${challenges[i].title}',
                                ),
                                subtitle: Text(challenges[i].hint),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  key: const ValueKey('starter-list-card'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${hobby.name} starter list',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'What you need:',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        for (final supply
                            in HobbyChallenges.starterFor(hobby.name).supplies)
                          Text('• $supply'),
                        const SizedBox(height: 6),
                        Text(
                          'Estimated starter cost: '
                          '${HobbyChallenges.starterFor(hobby.name).estimatedCost}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'How to start:',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        for (final step
                            in HobbyChallenges.starterFor(hobby.name).steps)
                          Text('• $step'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  key: const ValueKey('hobby-start-activity'),
                  onPressed: () => _startActivity(context),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: Text(hobby.actionLabel),
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  key: const ValueKey('hobby-detail-quiz'),
                  onPressed: () => openHobbyQuiz(
                    context,
                    profile: profile,
                    quiz: quiz,
                  ),
                  icon: const Icon(Icons.quiz_rounded),
                  label: Text('Take ${hobby.name} quiz'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const ValueKey('hobby-detail-gallery'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          MyGalleryPage(profile: profile),
                    ),
                  ),
                  icon: const Icon(Icons.collections_bookmark_outlined),
                  label: const Text('View in My Gallery'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const ValueKey('hobby-detail-progress'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => ProgressPage(profile: profile),
                    ),
                  ),
                  icon: const Icon(Icons.bar_chart_rounded),
                  label: const Text('See my progress'),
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

class HobbyQuizzes {
  static const List<InterestQuiz> all = [
    ...ClassicQuizzes.all,
    ...InterestQuizzes.all,
  ];

  static InterestQuiz byHobby(String hobby) => all.firstWhere(
    (quiz) => quiz.hobby == hobby,
    orElse: () => all.first,
  );
}

class QuizPage extends StatefulWidget {
  const QuizPage({required this.profile, super.key});

  final UserProfile profile;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  void _reload() => setState(() {});

  Future<void> _takeQuiz(InterestQuiz quiz) async {
    await openHobbyQuiz(context, profile: widget.profile, quiz: quiz);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Quiz'),
        actions: [
          IconButton(
            tooltip: 'Refresh quizzes',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: FutureBuilder<void>(
              future: Future.wait([
                InterestQuizStore.load(profileId: widget.profile.id),
                HobbyQuizAttemptStore.load(profileId: widget.profile.id),
              ]),
              builder: (context, snapshot) {
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      key: const ValueKey('quiz-section'),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.quiz_rounded,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Quiz',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Separate 6-question quizzes for all six hobbies: '
                            'favourite designs, colours, decorations, and experience.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          FutureBuilder<List<InterestQuizAnswer>>(
                            future: InterestQuizStore.load(
                              profileId: widget.profile.id,
                            ),
                            builder: (context, interestSnapshot) {
                              return FutureBuilder<List<HobbyQuizAttempt>>(
                                future: HobbyQuizAttemptStore.load(
                                  profileId: widget.profile.id,
                                ),
                                builder: (context, classicSnapshot) {
                                  final savedHobbies = <String>{
                                    for (final answer
                                        in interestSnapshot.data ??
                                            const <InterestQuizAnswer>[])
                                      answer.hobby,
                                    for (final attempt
                                        in classicSnapshot.data ??
                                            const <HobbyQuizAttempt>[])
                                      attempt.hobby,
                                  };
                                  return Column(
                                    children: [
                                      for (final quiz in HobbyQuizzes.all)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                quiz.icon,
                                                size: 20,
                                                color: colorScheme.primary,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(quiz.hobby),
                                                    if (savedHobbies
                                                        .contains(quiz.hobby))
                                                      Text(
                                                        'Saved your 6 answers',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color: colorScheme
                                                                  .primary,
                                                            ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              FilledButton.tonal(
                                                key: ValueKey(
                                                  'interest-quiz-${quiz.hobby}',
                                                ),
                                                onPressed: () =>
                                                    _takeQuiz(quiz),
                                                child: const Text('Take quiz'),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class HobbyProgress {
  const HobbyProgress({
    required this.name,
    required this.completedActivities,
    required this.savedArtworks,
    required this.challengeDays,
    required this.quizResults,
  });

  final String name;
  final int completedActivities;
  final int savedArtworks;
  final int challengeDays;
  final List<String> quizResults;

  String get latestQuiz =>
      quizResults.isEmpty ? 'No quiz result yet' : quizResults.first;

  int get attendedQuizzes => quizResults.length;

  bool get isCompleted => savedArtworks > 0 && quizResults.isNotEmpty;
}

class ProgressStore {
  const ProgressStore._();

  static final hobbies = HobbyCatalog.all.map((hobby) => hobby.name).toList();

  static Future<List<HobbyProgress>> load(String profileId) async {
    final items = await MyGalleryStore.load(profileId: profileId);
    final interestAnswers = await InterestQuizStore.load(profileId: profileId);
    final quizAttempts =
        await HobbyQuizAttemptStore.load(profileId: profileId);
    final challengeDays =
        await SevenDayChallengeStore.load(profileId: profileId);
    final preferences = await SharedPreferences.getInstance();
    final records =
        preferences.getStringList(MoodTrackerStore.storageKey) ??
        const <String>[];
    final completedSessions = records
        .map(MoodSession.fromJson)
        .where(
          (session) =>
              session.profileId == profileId && session.afterMood != null,
        )
        .toList();

    return [
      for (final hobby in hobbies)
        _buildProgress(
          hobby,
          items: items,
          completedSessions: completedSessions,
          interestAnswers: interestAnswers,
          quizAttempts: quizAttempts,
          challengeDays: challengeDays[hobby] ?? const <int>{},
        ),
    ];
  }

  static HobbyProgress _buildProgress(
    String hobby, {
    required List<GalleryItem> items,
    required List<MoodSession> completedSessions,
    required List<InterestQuizAnswer> interestAnswers,
    required List<HobbyQuizAttempt> quizAttempts,
    required Set<int> challengeDays,
  }) {
    int savedArtworks = 0;
    final quizResults = <String>[];

    for (final item in items) {
      switch (hobby) {
        case 'Drawing':
          if (item.drawing == null) continue;
          savedArtworks++;
          final drawing = item.drawing!;
          if (drawing.feeling != null || drawing.enjoyment != null) {
            quizResults.add(
              'Felt ${drawing.feeling ?? 'not recorded'}; ${drawing.enjoyment ?? 'not recorded'}',
            );
          }
        case 'Mandala Art':
          if (item.mandala == null) continue;
          savedArtworks++;
          final mandala = item.mandala!;
          if (mandala.colorMood != null ||
              mandala.relaxation != null ||
              mandala.enjoyment != null) {
            quizResults.add(
              'Colors ${mandala.colorMood ?? 'not recorded'}; ${mandala.relaxation ?? 'not recorded'}; ${mandala.enjoyment ?? 'not recorded'}',
            );
          }
        case 'Makeup Artist':
          if (item.makeup == null) continue;
          savedArtworks++;
          final look = item.makeup!;
          if (look.enjoyment != null || look.ease != null) {
            quizResults.add(
              '${look.enjoyment ?? 'not recorded'}; ease ${look.ease ?? 'not recorded'}',
            );
          }
        default:
          final scene = item.scene;
          if (scene == null || scene.hobby != hobby) continue;
          savedArtworks++;
          if (scene.quizAnswers.length >= 2) {
            quizResults.add(
              'Quiz: ${scene.quizAnswers.first}; ${scene.quizAnswers.last}',
            );
          }
      }
    }

    for (final answer in interestAnswers.where(
      (entry) => entry.hobby == hobby && entry.answers.length >= 2,
    )) {
      quizResults.add(
        'Quiz: ${answer.answers.first}; ${answer.answers.last}',
      );
    }
    for (final attempt in quizAttempts.where(
      (entry) => entry.hobby == hobby && entry.answers.length >= 2,
    )) {
      quizResults.add(
        'Quiz: ${attempt.answers.first}; ${attempt.answers.last}',
      );
    }

    final sessionCount = completedSessions
        .where((session) => session.activity == hobby)
        .length;
    return HobbyProgress(
      name: hobby,
      completedActivities: math.max(sessionCount, savedArtworks),
      savedArtworks: savedArtworks,
      challengeDays: challengeDays.length,
      quizResults: quizResults,
    );
  }
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({
    this.profile = ProfileStore.defaultProfile,
    super.key,
  });

  final UserProfile profile;

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  late Future<List<HobbyProgress>> _progress;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _progress = ProgressStore.load(widget.profile.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Progress'),
        actions: [
          IconButton(
            tooltip: 'Refresh progress',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: FutureBuilder<List<HobbyProgress>>(
              future: _progress,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Could not load progress: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final entries = snapshot.data!;
                final totalCompleted = entries.fold<int>(
                  0,
                  (sum, entry) => sum + entry.completedActivities,
                );
                final totalSaved = entries.fold<int>(
                  0,
                  (sum, entry) => sum + entry.savedArtworks,
                );
                final totalQuizzes = entries.fold<int>(
                  0,
                  (sum, entry) => sum + entry.quizResults.length,
                );
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      key: const ValueKey('progress-summary'),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your progress',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text('Completed activities: $totalCompleted'),
                          Text('Saved artworks: $totalSaved'),
                          Text('Quiz results: $totalQuizzes'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Card(
                          key: ValueKey('progress-${entry.name}'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        entry.isCompleted
                                            ? 'Completed'
                                            : 'In progress',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Completed: ${entry.completedActivities} · '
                                  'Saved artworks: ${entry.savedArtworks} · '
                                  'Attended quizzes: ${entry.attendedQuizzes}',
                                ),
                                Text(
                                  '7-day challenge: ${entry.challengeDays}/7 days',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Latest quiz result: ${entry.latestQuiz}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
