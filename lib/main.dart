import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReelsWheelsApp());
}

class ShortClipItem {
  final String id;
  final String sourceType; // 'REELS' أو 'YOUTUBE' أو 'LONG'
  final String creator;
  final String handle;
  final String title;
  final String category;
  final int durationSeconds;
  final int baseViews;
  final int baseLikes;
  final Color accentColor;
  final IconData badgeIcon;
  final bool isUserClip;

  const ShortClipItem({
    required this.id,
    required this.sourceType,
    required this.creator,
    required this.handle,
    required this.title,
    required this.category,
    required this.durationSeconds,
    required this.baseViews,
    required this.baseLikes,
    required this.accentColor,
    required this.badgeIcon,
    this.isUserClip = false,
  });

  String get formattedDuration {
    final mins = durationSeconds ~/ 60;
    final secs = durationSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sourceType': sourceType,
        'creator': creator,
        'handle': handle,
        'title': title,
        'category': category,
        'durationSeconds': durationSeconds,
        'baseViews': baseViews,
        'baseLikes': baseLikes,
        'accentColor': accentColor.value,
        'isUserClip': isUserClip,
      };

  factory ShortClipItem.fromJson(Map<String, dynamic> json) {
    final sType = json['sourceType'] as String? ?? 'REELS';
    return ShortClipItem(
      id: json['id'] as String? ?? 'user_clip',
      sourceType: sType,
      creator: json['creator'] as String? ?? 'حسابي',
      handle: json['handle'] as String? ?? '@my.channel',
      title: json['title'] as String? ?? 'مقطعي المنشور',
      category: json['category'] as String? ?? 'مقاطعي',
      durationSeconds: json['durationSeconds'] as int? ?? 45,
      baseViews: json['baseViews'] as int? ?? 100,
      baseLikes: json['baseLikes'] as int? ?? 10,
      accentColor: Color(json['accentColor'] as int? ?? 0xFFEC4899),
      badgeIcon: sType == 'YOUTUBE'
          ? Icons.smart_display_rounded
          : (sType == 'LONG' ? Icons.video_library_rounded : Icons.movie_filter_rounded),
      isUserClip: json['isUserClip'] as bool? ?? true,
    );
  }
}

class QuestItem {
  final String id;
  final String period; // 'يومية'، 'أسبوعية'، 'شهرية'
  final String title;
  final int targetCount;
  final int currentCount;
  final double rewardDinar;
  final int rewardGems;
  final int rewardWheels;
  final bool claimed;

  const QuestItem({
    required this.id,
    required this.period,
    required this.title,
    required this.targetCount,
    required this.currentCount,
    required this.rewardDinar,
    this.rewardGems = 0,
    this.rewardWheels = 0,
    this.claimed = false,
  });

  QuestItem copyWith({
    int? currentCount,
    bool? claimed,
  }) {
    return QuestItem(
      id: id,
      period: period,
      title: title,
      targetCount: targetCount,
      currentCount: currentCount ?? this.currentCount,
      rewardDinar: rewardDinar,
      rewardGems: rewardGems,
      rewardWheels: rewardWheels,
      claimed: claimed ?? this.claimed,
    );
  }
}

class ClipBoostStats {
  int boostedViews;
  int boostedLikes;
  int boostedFollowers;

  ClipBoostStats({
    this.boostedViews = 0,
    this.boostedLikes = 0,
    this.boostedFollowers = 0,
  });
}

class ReelsWheelsApp extends StatelessWidget {
  const ReelsWheelsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ريلز ويوتيوب والعجلات',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEC4899),
          brightness: Brightness.dark,
          surface: const Color(0xFF121218),
        ),
        scaffoldBackgroundColor: const Color(0xFF09090D),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E0E14),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainReelsWheelsScreen(),
    );
  }
}

class MainReelsWheelsScreen extends StatefulWidget {
  const MainReelsWheelsScreen({super.key});

  @override
  State<MainReelsWheelsScreen> createState() => _MainReelsWheelsScreenState();
}

class _MainReelsWheelsScreenState extends State<MainReelsWheelsScreen>
    with SingleTickerProviderStateMixin {
  static const List<ShortClipItem> _defaultClips = [
    ShortClipItem(
      id: 'c1',
      sourceType: 'REELS',
      creator: 'مقتدى ستوديو',
      handle: '@moqtada.reels',
      title: 'أجمل لقطات ريلز سريعة ومؤثرات بصرية مميزة',
      category: 'ريلز جميل',
      durationSeconds: 28,
      baseViews: 14200,
      baseLikes: 1420,
      accentColor: Color(0xFFEC4899),
      badgeIcon: Icons.movie_filter_rounded,
    ),
    ShortClipItem(
      id: 'c2',
      sourceType: 'YOUTUBE',
      creator: 'قناة يوتيوب شورتس',
      handle: '@yt.shorts.pro',
      title: 'مقطع يوتيوب قصير — مهارات ولقطات حماسية عالية الدقة',
      category: 'يوتيوب',
      durationSeconds: 54,
      baseViews: 28900,
      baseLikes: 2890,
      accentColor: Color(0xFFEF4444),
      badgeIcon: Icons.smart_display_rounded,
    ),
    ShortClipItem(
      id: 'c3',
      sourceType: 'LONG',
      creator: 'استوديو المقاطع الطويلة',
      handle: '@long.videos.hd',
      title: 'مقطع طويل كامل — جولة تحليلية وتوثيقية ممتعة',
      category: 'مقطع طويل',
      durationSeconds: 425,
      baseViews: 19500,
      baseLikes: 1950,
      accentColor: Color(0xFF8B5CF6),
      badgeIcon: Icons.video_library_rounded,
    ),
    ShortClipItem(
      id: 'c4',
      sourceType: 'YOUTUBE',
      creator: 'عالم المقاطع',
      handle: '@world.clips',
      title: 'أفضل لقطات يوتيوب المجمعة بجودة مشاهدة سريعة',
      category: 'يوتيوب',
      durationSeconds: 195,
      baseViews: 41500,
      baseLikes: 4150,
      accentColor: Color(0xFFF59E0B),
      badgeIcon: Icons.play_circle_fill_rounded,
    ),
    ShortClipItem(
      id: 'c5',
      sourceType: 'REELS',
      creator: 'لحظات مختارة',
      handle: '@top.moments',
      title: 'مقطع ريلز متنوع مناسب للمشاهدة السريعة واللايكات',
      category: 'ريلز جميل',
      durationSeconds: 35,
      baseViews: 6750,
      baseLikes: 675,
      accentColor: Color(0xFF10B981),
      badgeIcon: Icons.bolt_rounded,
    ),
  ];

  List<ShortClipItem> _userClips = [];
  String? _selectedStockClipId;

  // التنقل السفلي من اليسار لليمين في واجهة RTL:
  // اليسار (index 0): الحساب
  // وسط-يسار (index 1): المهام
  // وسط-يمين (index 2): يوتيوب (مقاطع الريلز واليوتيوب والمقاطع الطويلة)
  // اليمين (index 3): العجلات
  int _bottomNavIndex = 2;

  // 0: مهام يومية، 1: مهام أسبوعية، 2: مهام شهرية
  int _questTabIndex = 0;

  // رصيد مزيف للعجلات فقط + جواهر + عجلات مجانية متاحة
  double _fakeDinarBalance = 1000.0;
  int _gemsBalance = 25;
  int _freeWheelsCount = 2;

  int _watchedClipsCount = 0;
  int _likedClipsCount = 0;
  int _followedCreatorsCount = 0;

  final Set<String> _likedClipIds = {};
  final Set<String> _followedHandles = {};
  final Map<String, ClipBoostStats> _clipBoosts = {};

  bool _isSpinningWheel = false;
  String _lastWheelPrize = 'اضغط على تدوير العجلة لربح مشاهدات أو لايكات أو متابعات';
  final Random _rng = Random();
  late final AnimationController _wheelSpinController;

  List<QuestItem> _quests = [];

  List<ShortClipItem> get _allClips => [..._userClips, ..._defaultClips];

  @override
  void initState() {
    super.initState();
    _wheelSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _initDefaultQuests();
    _loadSavedState();
  }

  @override
  void dispose() {
    _wheelSpinController.dispose();
    super.dispose();
  }

  void _initDefaultQuests() {
    _quests = [
      // مهام يومية (تتجدد كل يوم)
      QuestItem(
        id: 'd_watch_1',
        period: 'يومية',
        title: 'شاهد مقطعاً واحداً (مكافأة بدائية ربع دينار)',
        targetCount: 1,
        currentCount: _watchedClipsCount,
        rewardDinar: 0.25,
      ),
      QuestItem(
        id: 'd_watch_10',
        period: 'يومية',
        title: 'شاهد 10 مقاطع ريلز أو يوتيوب',
        targetCount: 10,
        currentCount: _watchedClipsCount,
        rewardDinar: 15.0,
        rewardGems: 3,
      ),
      QuestItem(
        id: 'd_like_5',
        period: 'يومية',
        title: 'ضع لايك على 5 مقاطع',
        targetCount: 5,
        currentCount: _likedClipsCount,
        rewardDinar: 10.0,
        rewardGems: 2,
      ),
      QuestItem(
        id: 'd_follow_10',
        period: 'يومية',
        title: 'تابع أكثر من 10 حسابات / قنوات',
        targetCount: 10,
        currentCount: _followedCreatorsCount,
        rewardDinar: 25.0,
        rewardGems: 5,
      ),
      // مهام أسبوعية (تتجدد كل أسبوع)
      QuestItem(
        id: 'w_watch_50',
        period: 'أسبوعية',
        title: 'شاهد 50 مقطعاً خلال الأسبوع',
        targetCount: 50,
        currentCount: _watchedClipsCount,
        rewardDinar: 250.0,
        rewardGems: 10,
        rewardWheels: 2,
      ),
      QuestItem(
        id: 'w_watch_100',
        period: 'أسبوعية',
        title: 'شاهد 100 مقطع وافتح عجلة مجانية',
        targetCount: 100,
        currentCount: _watchedClipsCount,
        rewardDinar: 500.0,
        rewardGems: 15,
        rewardWheels: 3,
      ),
      // مهام شهرية (تتجدد كل شهر)
      QuestItem(
        id: 'm_watch_250',
        period: 'شهرية',
        title: 'ماراثون المشاهدة الشهري: 250 مقطعاً',
        targetCount: 250,
        currentCount: _watchedClipsCount,
        rewardDinar: 2500.0,
        rewardGems: 40,
        rewardWheels: 5,
      ),
      QuestItem(
        id: 'm_follow_50',
        period: 'شهرية',
        title: 'دعم صناع المحتوى الشهري: 50 متابعة ولايك',
        targetCount: 50,
        currentCount: _followedCreatorsCount + _likedClipsCount,
        rewardDinar: 1500.0,
        rewardGems: 25,
        rewardWheels: 3,
      ),
    ];
  }

  void _syncQuestsProgress() {
    _quests = _quests.map((q) {
      int updated = q.currentCount;
      if (q.id == 'd_watch_1' ||
          q.id == 'd_watch_10' ||
          q.id == 'w_watch_50' ||
          q.id == 'w_watch_100' ||
          q.id == 'm_watch_250') {
        updated = _watchedClipsCount;
      } else if (q.id == 'd_like_5') {
        updated = _likedClipsCount;
      } else if (q.id == 'd_follow_10') {
        updated = _followedCreatorsCount;
      } else if (q.id == 'm_follow_50') {
        updated = _followedCreatorsCount + _likedClipsCount;
      }
      return q.copyWith(currentCount: updated);
    }).toList();
  }

  Future<void> _loadSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedClipsRaw = prefs.getString('rw_user_clips');
    List<ShortClipItem> loadedUserClips = [];
    if (savedClipsRaw != null && savedClipsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedClipsRaw) as List<dynamic>;
        loadedUserClips = decoded
            .map((e) => ShortClipItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _userClips = loadedUserClips;
      _fakeDinarBalance = prefs.getDouble('rw_fake_dinar') ?? 1000.0;
      _gemsBalance = prefs.getInt('rw_gems') ?? 25;
      _freeWheelsCount = prefs.getInt('rw_free_wheels') ?? 2;
      _watchedClipsCount = prefs.getInt('rw_watched') ?? 0;
      _likedClipsCount = prefs.getInt('rw_liked') ?? 0;
      _followedCreatorsCount = prefs.getInt('rw_followed') ?? 0;
      _syncQuestsProgress();
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('rw_fake_dinar', _fakeDinarBalance);
    await prefs.setInt('rw_gems', _gemsBalance);
    await prefs.setInt('rw_free_wheels', _freeWheelsCount);
    await prefs.setInt('rw_watched', _watchedClipsCount);
    await prefs.setInt('rw_liked', _likedClipsCount);
    await prefs.setInt('rw_followed', _followedCreatorsCount);
    await prefs.setString(
      'rw_user_clips',
      jsonEncode(_userClips.map((c) => c.toJson()).toList()),
    );
  }

  void _openPublishClipDialog({bool longClipPreset = false}) {
    final titleCtrl = TextEditingController();
    final durationCtrl = TextEditingController(text: longClipPreset ? '360' : '45');
    String selectedType = longClipPreset ? 'LONG' : 'REELS';

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlg) {
            return AlertDialog(
              backgroundColor: const Color(0xFF14141D),
              title: Text(longClipPreset ? 'نشر مقطع طويل' : 'نشر مقطعك'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'عنوان المقطع',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'نوع المقطع',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'REELS', child: Text('ريلز (REELS)')),
                        DropdownMenuItem(value: 'YOUTUBE', child: Text('يوتيوب (YOUTUBE)')),
                        DropdownMenuItem(value: 'LONG', child: Text('مقطع طويل (LONG)')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDlg(() {
                            selectedType = val;
                            if (val == 'LONG' && durationCtrl.text == '45') {
                              durationCtrl.text = '360';
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'مدة المقطع بالثواني (مثال: 360 لمقطع 6 دقائق)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () async {
                    final parsedDur = int.tryParse(durationCtrl.text.trim()) ?? 45;
                    final effectiveType = parsedDur >= 180 ? 'LONG' : selectedType;
                    final clipTitle = titleCtrl.text.trim().isEmpty
                        ? (effectiveType == 'LONG'
                            ? 'مقطعي الطويل الجديد'
                            : 'مقطعي الجديد')
                        : titleCtrl.text.trim();
                    final newClip = ShortClipItem(
                      id: 'my_${DateTime.now().millisecondsSinceEpoch}',
                      sourceType: effectiveType,
                      creator: 'مقطعي (حسابي)',
                      handle: '@my.account',
                      title: clipTitle,
                      category: effectiveType == 'LONG' ? 'مقطع طويل' : 'مقاطعي',
                      durationSeconds: parsedDur.clamp(5, 7200),
                      baseViews: 100,
                      baseLikes: 10,
                      accentColor: const Color(0xFF10B981),
                      badgeIcon: effectiveType == 'YOUTUBE'
                          ? Icons.smart_display_rounded
                          : (effectiveType == 'LONG'
                              ? Icons.video_library_rounded
                              : Icons.movie_filter_rounded),
                      isUserClip: true,
                    );
                    setState(() {
                      _userClips.insert(0, newClip);
                      _selectedStockClipId = newClip.id;
                    });
                    await _saveState();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEC4899)),
                  child: const Text('نشر المقطع'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _onWatchClip(ShortClipItem clip) {
    setState(() {
      _watchedClipsCount++;
      _fakeDinarBalance += 0.25;
      _syncQuestsProgress();
    });
    _saveState();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت مشاهدة "${clip.title}" (+0.25 دينار مزيف للعجلات)'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _onToggleLike(ShortClipItem clip) {
    setState(() {
      if (_likedClipIds.contains(clip.id)) {
        _likedClipIds.remove(clip.id);
      } else {
        _likedClipIds.add(clip.id);
        _likedClipsCount++;
        _syncQuestsProgress();
      }
    });
    _saveState();
  }

  void _onToggleFollow(ShortClipItem clip) {
    setState(() {
      if (_followedHandles.contains(clip.handle)) {
        _followedHandles.remove(clip.handle);
      } else {
        _followedHandles.add(clip.handle);
        _followedCreatorsCount++;
        _syncQuestsProgress();
      }
    });
    _saveState();
  }

  void _claimQuest(QuestItem quest) {
    if (quest.claimed || quest.currentCount < quest.targetCount) return;
    setState(() {
      _fakeDinarBalance += quest.rewardDinar;
      _gemsBalance += quest.rewardGems;
      _freeWheelsCount += quest.rewardWheels;
      _quests = _quests
          .map((item) => item.id == quest.id ? item.copyWith(claimed: true) : item)
          .toList();
    });
    _saveState();
  }

  void _resetPeriodQuests(String period) {
    setState(() {
      _quests = _quests
          .map((item) => item.period == period ? item.copyWith(claimed: false) : item)
          .toList();
    });
    _saveState();
  }

  // حساب اللايكات التلقائية المتناسبة مع المشاهدات (مثال: 100 مشاهدة -> 10 لايكات، 10,000 مشاهدة -> 1,000 لايك، 100,000 مشاهدة -> 10,000 لايك)
  int _autoLikesForViews(int views) {
    return max(10, (views ~/ 10));
  }

  ShortClipItem _resolveTargetClip() {
    if (_selectedStockClipId != null) {
      final found = _allClips.where((c) => c.id == _selectedStockClipId).toList();
      if (found.isNotEmpty) return found.first;
    }
    if (_userClips.isNotEmpty) return _userClips.first;
    return _defaultClips.first;
  }

  Future<void> _spinWheel({
    required String wheelMode, // 'long_views', 'youtube_promo', 'followers_promo'
    required double costDinar,
    required bool useFreeWheel,
  }) async {
    if (_isSpinningWheel) return;
    if (useFreeWheel) {
      if (_freeWheelsCount <= 0) return;
    } else if (_fakeDinarBalance < costDinar) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تحتاج ${costDinar.toInt()} دينار مزيف لتدوير هذه العجلة، أكمل المهام لزيادة الرصيد'),
        ),
      );
      return;
    }

    setState(() {
      _isSpinningWheel = true;
      if (useFreeWheel) {
        _freeWheelsCount--;
      } else {
        _fakeDinarBalance -= costDinar;
      }
    });

    await _wheelSpinController.forward(from: 0);

    final targetClip = _resolveTargetClip();
    final boost = _clipBoosts.putIfAbsent(targetClip.id, () => ClipBoostStats());

    String prizeText;
    if (wheelMode == 'long_views') {
      const prizes = [10000, 25000, 50000, 100000];
      final wonViews = prizes[_rng.nextInt(prizes.length)];
      final wonLikes = _autoLikesForViews(wonViews);
      boost.boostedViews += wonViews;
      boost.boostedLikes += wonLikes;
      prizeText =
          'عجلة المقاطع الطويلة: ربحت +$wonViews مشاهدة و +$wonLikes لايك لمقطع "${targetClip.title}"';
    } else if (wheelMode == 'youtube_promo') {
      const prizes = [1000, 5000, 10000, 25000];
      final wonViews = prizes[_rng.nextInt(prizes.length)];
      final wonLikes = _autoLikesForViews(wonViews);
      boost.boostedViews += wonViews;
      boost.boostedLikes += wonLikes;
      prizeText =
          'عجلة يوتيوب: ربحت +$wonViews مشاهدة و +$wonLikes لايك لمقطع "${targetClip.title}"';
    } else {
      const followerPrizes = [1, 25, 100, 500, 1000, 5000];
      final wonFollowers = followerPrizes[_rng.nextInt(followerPrizes.length)];
      boost.boostedFollowers += wonFollowers;
      _followedCreatorsCount += wonFollowers;
      _syncQuestsProgress();
      prizeText =
          'عجلة المتابعين: ربحت +$wonFollowers متابع (الحد الأقصى 5,000) لحساب "${targetClip.creator}"';
    }

    setState(() {
      _isSpinningWheel = false;
      _lastWheelPrize = prizeText;
    });
    _saveState();
  }

  void _promoteSelectedClipFromStock({
    required String boostType, // 'views_likes' أو 'followers'
    required int amount,
  }) {
    final clip = _resolveTargetClip();
    final boost = _clipBoosts.putIfAbsent(clip.id, () => ClipBoostStats());
    setState(() {
      if (boostType == 'views_likes') {
        boost.boostedViews += amount;
        boost.boostedLikes += _autoLikesForViews(amount);
        _lastWheelPrize =
            'تم ترويج "${clip.title}" من المخزون: +$amount مشاهدة و +${_autoLikesForViews(amount)} لايك';
      } else {
        final allowed = amount.clamp(1, 5000);
        boost.boostedFollowers = (boost.boostedFollowers + allowed).clamp(0, 5000);
        _followedCreatorsCount += allowed;
        _syncQuestsProgress();
        _lastWheelPrize =
            'تم ترويج المتابعين لحساب "${clip.creator}": +$allowed متابع';
      }
    });
    _saveState();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_lastWheelPrize)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الفلوس مزيفة فقط للعجلات',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFBBF24),
              ),
            ),
            Text(
              'رصيد العجلات المزيف: ${_fakeDinarBalance.toStringAsFixed(2)} د.ع',
              style: const TextStyle(fontSize: 11.5, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.diamond_rounded, color: Color(0xFF38BDF8), size: 17),
                const SizedBox(width: 4),
                Text(
                  '$_gemsBalance',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFEC4899),
              child: Icon(Icons.person, color: Colors.white, size: 19),
            ),
          ),
        ],
      ),
      body: _buildCurrentPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: (idx) => setState(() => _bottomNavIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0E0E14),
        selectedItemColor: const Color(0xFFEC4899),
        unselectedItemColor: Colors.white60,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_rounded),
            label: 'الحساب',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt_rounded),
            label: 'المهام',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.ondemand_video_rounded),
            label: 'يوتيوب',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes_rounded),
            label: 'العجلات',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_bottomNavIndex) {
      case 0:
        return _buildAccountPage();
      case 1:
        return _buildQuestsPage();
      case 2:
        return _buildReelsAndYoutubePage();
      case 3:
      default:
        return _buildWheelsPage();
    }
  }

  Widget _buildAccountPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF14141D),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFEC4899),
                child: Icon(Icons.person, size: 32, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'حساب المشاهد والمروج',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'جواهرك: $_gemsBalance • عجلات مجانية: $_freeWheelsCount',
                      style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 13),
                    ),
                    Text(
                      'رصيد مزيف للعجلات: ${_fakeDinarBalance.toStringAsFixed(2)} دينار',
                      style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _StatBox(label: 'المقاطع المشاهدة', value: '$_watchedClipsCount'),
            const SizedBox(width: 10),
            _StatBox(label: 'اللايكات', value: '$_likedClipsCount'),
            const SizedBox(width: 10),
            _StatBox(label: 'المتابعات', value: '$_followedCreatorsCount'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF14141D),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFBBF24).withValues(alpha: 0.35)),
          ),
          child: const Text(
            'ملاحظة: الفلوس الموجودة في هذا التطبيق مزيفة وتُستخدم حصراً داخل العجلات والمهام الترويجية ولا تمثل أموالاً حقيقية.',
            style: TextStyle(color: Color(0xFFFDE68A), fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestsPage() {
    const periods = ['يومية', 'أسبوعية', 'شهرية'];
    final activePeriod = periods[_questTabIndex];
    final periodQuests = _quests.where((q) => q.period == activePeriod).toList();

    return Row(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'قائمة المهام ($activePeriod)',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                  TextButton(
                    onPressed: () => _resetPeriodQuests(activePeriod),
                    child: const Text('تجديد الدورة'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...periodQuests.map((quest) {
                final completed = quest.currentCount >= quest.targetCount;
                final progress =
                    (quest.currentCount / quest.targetCount).clamp(0.0, 1.0);
                return Card(
                  color: const Color(0xFF14141D),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: completed
                          ? const Color(0xFF10B981).withValues(alpha: 0.5)
                          : Colors.white12,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          quest.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: progress,
                          color: const Color(0xFF10B981),
                          backgroundColor: Colors.white12,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'التقدم: ${quest.currentCount}/${quest.targetCount} • جائزة: ${quest.rewardDinar} د (مزيف)${quest.rewardGems > 0 ? ' + ${quest.rewardGems} جوهرة' : ''}${quest.rewardWheels > 0 ? ' + ${quest.rewardWheels} عجلة' : ''}',
                                style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                              ),
                            ),
                            const SizedBox(width: 6),
                            FilledButton(
                              onPressed: completed && !quest.claimed
                                  ? () => _claimQuest(quest)
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              child: Text(
                                quest.claimed ? 'تم الاستلام' : 'استلام',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const Divider(height: 22, color: Colors.white12),
              // جوا المهام: قسم نشر مقطع + نشر مقطعك
              const Text(
                'نشر المقاطع ومقاطعك',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF34D399)),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openPublishClipDialog(longClipPreset: false),
                      icon: const Icon(Icons.video_call_rounded),
                      label: const Text('نشر مقطع'),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEC4899)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openPublishClipDialog(longClipPreset: true),
                      icon: const Icon(Icons.movie_creation_rounded),
                      label: const Text('نشر مقطعك'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_userClips.isEmpty)
                const Text(
                  'لم تقم بنشر مقاطع بعد. اضغط على "نشر مقطع" أو "نشر مقطعك" لإضافة مقطعك.',
                  style: TextStyle(color: Colors.white60, fontSize: 12.5),
                )
              else
                ..._userClips.map((uc) {
                  final boost = _clipBoosts[uc.id] ?? ClipBoostStats();
                  return Card(
                    color: const Color(0xFF1A1424),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(uc.badgeIcon, color: const Color(0xFF34D399)),
                      title: Text(uc.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                      subtitle: Text(
                        'المدة: ${uc.formattedDuration} • مشاهدات: ${uc.baseViews + boost.boostedViews} • لايكات: ${uc.baseLikes + boost.boostedLikes}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
        const VerticalDivider(width: 1, color: Colors.white12),
        NavigationRail(
          backgroundColor: const Color(0xFF0E0E14),
          selectedIndex: _questTabIndex,
          onDestinationSelected: (idx) => setState(() => _questTabIndex = idx),
          labelType: NavigationRailLabelType.all,
          selectedIconTheme: const IconThemeData(color: Color(0xFFFBBF24)),
          selectedLabelTextStyle: const TextStyle(
            color: Color(0xFFFBBF24),
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          unselectedLabelTextStyle: const TextStyle(color: Colors.white70, fontSize: 10.5),
          destinations: const [
            NavigationRailDestination(
              icon: Icon(Icons.today_rounded),
              label: Text('مهام يومية'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.date_range_rounded),
              label: Text('مهام أسبوعية'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.calendar_month_rounded),
              label: Text('مهام شهرية'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReelsAndYoutubePage() {
    final clips = _allClips;
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: clips.length,
      itemBuilder: (context, idx) {
        final clip = clips[idx];
        final isLiked = _likedClipIds.contains(clip.id);
        final isFollowed = _followedHandles.contains(clip.handle);
        final boost = _clipBoosts[clip.id] ?? ClipBoostStats();
        final totalViews = clip.baseViews + boost.boostedViews;
        final totalLikes = clip.baseLikes + boost.boostedLikes + (isLiked ? 1 : 0);

        return Card(
          color: const Color(0xFF14141D),
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  gradient: LinearGradient(
                    colors: [
                      clip.accentColor.withValues(alpha: 0.45),
                      const Color(0xFF1A1A26),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Chip(
                              avatar: Icon(clip.badgeIcon, size: 16, color: Colors.white),
                              label: Text('${clip.sourceType} • ${clip.formattedDuration}'),
                              backgroundColor: Colors.black45,
                            ),
                          ],
                        ),
                        Text(
                          'مشاهدات: $totalViews${boost.boostedFollowers > 0 ? ' • متابعون: +${boost.boostedFollowers}' : ''}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Center(
                      child: FilledButton.icon(
                        onPressed: () => _onWatchClip(clip),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('شاهد المقطع الآن (+0.25 د مزيف)'),
                        style: FilledButton.styleFrom(
                          backgroundColor: clip.accentColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      clip.title,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _onToggleLike(clip),
                          icon: Icon(
                            isLiked ? Icons.favorite : Icons.favorite_border,
                            color: isLiked ? const Color(0xFFEC4899) : Colors.white70,
                          ),
                        ),
                        Text('$totalLikes'),
                      ],
                    ),
                    Expanded(
                      child: Text(
                        '${clip.creator} (${clip.handle})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _onToggleFollow(clip),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isFollowed ? const Color(0xFF10B981) : Colors.white30,
                        ),
                      ),
                      child: Text(
                        isFollowed ? 'متابَع' : 'متابعة',
                        style: TextStyle(
                          color: isFollowed ? const Color(0xFF10B981) : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWheelsPage() {
    final targetClip = _resolveTargetClip();
    final currentBoost = _clipBoosts[targetClip.id] ?? ClipBoostStats();
    final totalViews = targetClip.baseViews + currentBoost.boostedViews;
    final totalLikes = targetClip.baseLikes + currentBoost.boostedLikes;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1510),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFBBF24).withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              const Text(
                'الفلوس مزيفة فقط للعجلات',
                style: TextStyle(
                  color: Color(0xFFFBBF24),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'رصيدك المزيف للعجلات: ${_fakeDinarBalance.toStringAsFixed(2)} دينار • عجلات مجانية: $_freeWheelsCount',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              RotationTransition(
                turns: _wheelSpinController,
                child: const Icon(
                  Icons.track_changes_rounded,
                  size: 62,
                  color: Color(0xFFEC4899),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _lastWheelPrize,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF34D399),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // عجلة ترويج المقاطع الطويلة (تكلفة 15,000 مزيف — مشاهدات من 10,000 حتى 100,000 مع لايكات تلقائية)
        _WheelCard(
          title: 'عجلة ترويج المقاطع الطويلة (10,000 حتى 100,000 مشاهدة)',
          subtitle: 'عند ربح 10,000 مشاهدة تحصل تلقائياً على 1,000 لايك • وعند 100,000 تحصل على 10,000 لايك',
          costLabel: '15,000 دينار مزيف',
          canAffordPaid: !_isSpinningWheel && _fakeDinarBalance >= 15000,
          canAffordFree: !_isSpinningWheel && _freeWheelsCount > 0,
          onSpinPaid: () => _spinWheel(
            wheelMode: 'long_views',
            costDinar: 15000,
            useFreeWheel: false,
          ),
          onSpinFree: () => _spinWheel(
            wheelMode: 'long_views',
            costDinar: 0,
            useFreeWheel: true,
          ),
        ),
        const SizedBox(height: 12),
        // عجلة ترويج يوتيوب (تكلفة 25,000 مزيف — مشاهدات ولايكات لمقاطع يوتيوب)
        _WheelCard(
          title: 'عجلة ترويج يوتيوب والمشاهدات واللايكات',
          subtitle: 'مثال: 100 مشاهدة = 10 لايكات • 10,000 مشاهدة = 1,000 لايك تلقائي',
          costLabel: '25,000 دينار مزيف',
          canAffordPaid: !_isSpinningWheel && _fakeDinarBalance >= 25000,
          canAffordFree: !_isSpinningWheel && _freeWheelsCount > 0,
          onSpinPaid: () => _spinWheel(
            wheelMode: 'youtube_promo',
            costDinar: 25000,
            useFreeWheel: false,
          ),
          onSpinFree: () => _spinWheel(
            wheelMode: 'youtube_promo',
            costDinar: 0,
            useFreeWheel: true,
          ),
        ),
        const SizedBox(height: 12),
        // عجلة ترويج المتابعين (تكلفة 30,000 مزيف — من 1 حتى 5,000 متابع كحد أقصى)
        _WheelCard(
          title: 'عجلة ترويج المتابعين (من 1 حتى 5,000 متابع كحد أقصى)',
          subtitle: 'جوائز المتابعين: 1 • 25 • 100 • 500 • 1,000 • 5,000 متابع',
          costLabel: '30,000 دينار مزيف',
          canAffordPaid: !_isSpinningWheel && _fakeDinarBalance >= 30000,
          canAffordFree: !_isSpinningWheel && _freeWheelsCount > 0,
          onSpinPaid: () => _spinWheel(
            wheelMode: 'followers_promo',
            costDinar: 30000,
            useFreeWheel: false,
          ),
          onSpinFree: () => _spinWheel(
            wheelMode: 'followers_promo',
            costDinar: 0,
            useFreeWheel: true,
          ),
        ),
        const SizedBox(height: 16),
        // الترويجات والمخزون أسفل ترويج المشاهدات
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF14141D),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF34D399).withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ترويجاتك والمخزون',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF34D399)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: targetClip.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'اختر الفيديو من المقاطع / المخزون',
                  border: OutlineInputBorder(),
                ),
                items: _allClips
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          '${c.title} (${c.formattedDuration})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedStockClipId = val);
                },
              ),
              const SizedBox(height: 10),
              Text(
                'الفيديو المحدد: ${targetClip.title} • المشاهدات: $totalViews • اللايكات: $totalLikes • المتابعون المروجون: +${currentBoost.boostedFollowers}',
                style: const TextStyle(fontSize: 12.5, color: Colors.white70),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => _promoteSelectedClipFromStock(
                      boostType: 'views_likes',
                      amount: 10000,
                    ),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                    child: const Text('ترويج مشاهدات +10,000 (مع لايكات تلقائية)'),
                  ),
                  OutlinedButton(
                    onPressed: () => _promoteSelectedClipFromStock(
                      boostType: 'followers',
                      amount: 1000,
                    ),
                    child: const Text('ترويج متابعين +1,000'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF14141D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFFEC4899),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _WheelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String costLabel;
  final bool canAffordPaid;
  final bool canAffordFree;
  final VoidCallback onSpinPaid;
  final VoidCallback onSpinFree;

  const _WheelCard({
    required this.title,
    required this.subtitle,
    required this.costLabel,
    required this.canAffordPaid,
    required this.canAffordFree,
    required this.onSpinPaid,
    required this.onSpinFree,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF14141D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: const Color(0xFFEC4899).withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: canAffordPaid ? onSpinPaid : null,
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEC4899)),
                    child: Text('تدوير ($costLabel)', style: const TextStyle(fontSize: 11.5)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: canAffordFree ? onSpinFree : null,
                    child: const Text('عجلة مجانية', style: const TextStyle(fontSize: 11.5)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
