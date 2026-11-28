import 'dart:async';
import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const BaraAlSalfaApp());
}

class AppSwipeScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class BaraAlSalfaApp extends StatelessWidget {
  const BaraAlSalfaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppSwipeScrollBehavior(),
      title: 'برا السالفة',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF141124),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Container(
          color: const Color(0xFF0B0914),
          alignment: Alignment.center,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 430, maxHeight: 880),
            decoration: BoxDecoration(
              color: const Color(0xFF141124),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white12, width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C4DFF).withOpacity(0.25),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
        );
      },
      home: const HomeScreen(),
    );
  }
}

class CategoryItem {
  final String emoji;
  final Color color;
  final List<String> words;

  CategoryItem({required this.emoji, required this.color, required this.words});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, CategoryItem> categories = {
    'أكلات': CategoryItem(
      emoji: '🍔',
      color: const Color(0xFFFF7043),
      words: ['شاورما', 'منسف', 'بيتزا', 'كبسة', 'فلافل', 'برجر', 'سوشي', 'كنافة', 'ورق عنب', 'مندي', 'كشري', 'تبولة'],
    ),
    'أماكن': CategoryItem(
      emoji: '✈️',
      color: const Color(0xFF29B6F6),
      words: ['مطار', 'مستشفى', 'مكتبة', 'نادي رياضي', 'سينما', 'شاطئ', 'مدرسة', 'متحف', 'حديقة حيوان', 'مول تجاري', 'محطة قطار'],
    ),
    'حيوانات': CategoryItem(
      emoji: '🦁',
      color: const Color(0xFF66BB6A),
      words: ['أسد', 'بطريق', 'دلفين', 'زرافة', 'كنغر', 'صقر', 'تمساح', 'باندا', 'أخطبوط', 'فهد', 'بومة'],
    ),
    'أشياء': CategoryItem(
      emoji: '📱',
      color: const Color(0xFFAB47BC),
      words: ['سماعة', 'مفتاح', 'شاحن', 'نظارة شمسية', 'مظلة', 'ساعة يد', 'حقيبة سفر', 'مرآة', 'كاميرا', 'وسادة', 'مصباح'],
    ),
    'رياضة': CategoryItem(
      emoji: '⚽',
      color: const Color(0xFFFFCA28),
      words: ['كرة قدم', 'تنس', 'سباحة', 'كرة سلة', 'ملاكمة', 'رماية', 'ركوب خيل', 'تزلج', 'جمباز', 'كرة طائرة'],
    ),
    'أفلام ومسلسلات': CategoryItem(
      emoji: '🎬',
      color: const Color(0xFFEC407A),
      words: ['هاري بوتر', 'سبايدرمان', 'تايتانيك', 'باتمان', 'الأسد الملك', 'فروزن', 'باب الحارة', 'بريزون بريك', 'أفاتار'],
    ),
  };

  final List<String> players = ['Mohamad', 'Ghina', 'Massa'];
  final Map<String, int> scores = {'Mohamad': 0, 'Ghina': 0, 'Massa': 0};
  final TextEditingController _nameController = TextEditingController();
  final ScrollController _categoryScrollCtrl = ScrollController();

  String selectedCategory = 'أكلات';
  bool useTimer = true;
  int timerSeconds = 120;
  bool twoImpostors = false;

  final List<Color> avatarColors = const [
    Color(0xFF7C4DFF),
    Color(0xFFFF5252),
    Color(0xFF00BFA5),
    Color(0xFFFFAB40),
    Color(0xFF40C4FF),
    Color(0xFFE040FB),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _categoryScrollCtrl.dispose();
    super.dispose();
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty && !players.contains(name)) {
      setState(() {
        players.add(name);
        scores[name] = 0;
        _nameController.clear();
      });
    }
  }

  void _removePlayer(int index) {
    setState(() {
      final removed = players.removeAt(index);
      scores.remove(removed);
    });
  }

  void _startGame() {
    final cat = categories[selectedCategory]!;
    if (players.length < 3) {
      _showSnack('أضف 3 لاعبين على الأقل!');
      return;
    }
    if (twoImpostors && players.length < 5) {
      _showSnack('وضع جاسوسين يحتاج 5 لاعبين على الأقل!');
      return;
    }
    if (cat.words.length < 4) {
      _showSnack('يجب أن يحتوي التصنيف على 4 كلمات على الأقل!');
      return;
    }

    final random = Random();
    final secretWord = cat.words[random.nextInt(cat.words.length)];

    final indices = List.generate(players.length, (i) => i)..shuffle(random);
    final impostorIndices = indices.take(twoImpostors ? 2 : 1).toSet();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoleRevealScreen(
          players: players,
          secretWord: secretWord,
          impostorIndices: impostorIndices,
          categoryName: selectedCategory,
          categoryItem: cat,
          useTimer: useTimer,
          timerSeconds: timerSeconds,
          onRoundFinished: (roundPoints) {
            setState(() {
              roundPoints.forEach((player, pts) {
                scores[player] = (scores[player] ?? 0) + pts;
              });
            });
          },
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _openManageWordsSheet() {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1A36),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: CategoryEditorSheet(
          categories: categories,
          selectedCategory: selectedCategory,
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }

  void _openScoreboardSheet() {
    final sorted = players.toList()
      ..sort((a, b) => (scores[b] ?? 0).compareTo(scores[a] ?? 0));

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1A36),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏆 لوحة النقاط', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...List.generate(sorted.length, (i) {
                final name = sorted[i];
                final pts = scores[name] ?? 0;
                final medal = i == 0 ? '🥇' : i == 1 ? '🥈' : i == 2 ? '🥉' : '🎮';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Text(medal, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C4DFF).withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('$pts نقطة', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB388FF))),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    for (final p in players) {
                      scores[p] = 0;
                    }
                  });
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.restart_alt, color: Colors.redAccent),
                label: const Text('تصفير جميع النقاط', style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCat = categories[selectedCategory]!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🕵️‍♂️ ', style: TextStyle(fontSize: 22)),
            Text('برا السالفة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'النقاط',
            icon: const Icon(Icons.emoji_events_rounded, color: Colors.amber),
            onPressed: _openScoreboardSheet,
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF1A1630),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🕵️‍♂️ برا السالفة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('إعدادات اللعبة وتعديل الكلمات', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.category_rounded, color: Color(0xFF40C4FF)),
                title: const Text('تعديل التصنيفات والكلمات'),
                subtitle: const Text('أضف أو احذف كلمات وتصنيفات'),
                onTap: _openManageWordsSheet,
              ),
              const Divider(color: Colors.white12),
              SwitchListTile(
                secondary: const Icon(Icons.timer_rounded, color: Colors.amber),
                title: const Text('مؤقت النقاش (دقيقتان)'),
                value: useTimer,
                onChanged: (v) => setState(() => useTimer = v),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.group_add_rounded, color: Colors.pinkAccent),
                title: const Text('وضع 2 برا السالفة'),
                subtitle: const Text('لـ 5 لاعبين فأكثر'),
                value: twoImpostors,
                onChanged: (v) => setState(() => twoImpostors = v),
              ),
              const Divider(color: Colors.white12),
              ListTile(
                leading: const Icon(Icons.emoji_events_rounded, color: Colors.amber),
                title: const Text('عرض لوحة النقاط'),
                onTap: () {
                  Navigator.pop(context);
                  _openScoreboardSheet();
                },
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Categories Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('اختر التصنيف:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text('${activeCat.words.length} كلمة', style: TextStyle(color: activeCat.color, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 10),

            // Swipe / Drag / Scroll Categories Row
            Listener(
              onPointerSignal: (event) {
                if (event is PointerScrollEvent && _categoryScrollCtrl.hasClients) {
                  final nextOffset = (_categoryScrollCtrl.offset + event.scrollDelta.dy).clamp(
                    0.0,
                    _categoryScrollCtrl.position.maxScrollExtent,
                  );
                  _categoryScrollCtrl.jumpTo(nextOffset);
                }
              },
              child: SizedBox(
                height: 92,
                child: ListView.separated(
                  controller: _categoryScrollCtrl,
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.keys.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final catName = categories.keys.elementAt(index);
                    final item = categories[catName]!;
                    final isSelected = selectedCategory == catName;

                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = catName),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 105,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? item.color.withOpacity(0.25) : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected ? item.color : Colors.white12,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.emoji, style: const TextStyle(fontSize: 28)),
                            const SizedBox(height: 6),
                            Text(
                              catName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Add Player Input
            const Text('اللاعبون:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'اكتب اسم اللاعب...',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.06),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _addPlayer(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addPlayer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C4DFF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Icon(Icons.person_add_alt_1_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Players List with Avatars & Scores
            Expanded(
              child: ListView.builder(
                itemCount: players.length,
                itemBuilder: (context, index) {
                  final name = players[index];
                  final color = avatarColors[index % avatarColors.length];
                  final pts = scores[name] ?? 0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color,
                        child: Text(
                          name.characters.first.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('النقاط: $pts', style: const TextStyle(fontSize: 12, color: Colors.white60)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        onPressed: () => _removePlayer(index),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Start Button
            ElevatedButton.icon(
              onPressed: _startGame,
              icon: const Icon(Icons.play_arrow_rounded, size: 28),
              label: const Text('ابدأ الجولة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C4DFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryEditorSheet extends StatefulWidget {
  final Map<String, CategoryItem> categories;
  final String selectedCategory;
  final VoidCallback onChanged;

  const CategoryEditorSheet({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  State<CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<CategoryEditorSheet> {
  late String currentCat;
  final TextEditingController _wordCtrl = TextEditingController();
  final TextEditingController _newCatCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentCat = widget.selectedCategory;
  }

  void _addWord() {
    final w = _wordCtrl.text.trim();
    if (w.isNotEmpty && !widget.categories[currentCat]!.words.contains(w)) {
      setState(() {
        widget.categories[currentCat]!.words.add(w);
        _wordCtrl.clear();
      });
      widget.onChanged();
    }
  }

  void _addNewCategory() {
    final name = _newCatCtrl.text.trim();
    if (name.isNotEmpty && !widget.categories.containsKey(name)) {
      setState(() {
        widget.categories[name] = CategoryItem(
          emoji: '✨',
          color: const Color(0xFF26C6DA),
          words: ['كلمة 1', 'كلمة 2', 'كلمة 3', 'كلمة 4'],
        );
        currentCat = name;
        _newCatCtrl.clear();
      });
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.categories[currentCat]!.words;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SizedBox(
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('✏️ تعديل التصنيفات والكلمات', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newCatCtrl,
                    decoration: InputDecoration(
                      hintText: 'اسم تصنيف جديد (مثلاً: سيارات)',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.07),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _addNewCategory, child: const Text('إضافة تصنيف')),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: currentCat,
              dropdownColor: const Color(0xFF28224A),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.07),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              items: widget.categories.keys.map((k) {
                return DropdownMenuItem(value: k, child: Text('${widget.categories[k]!.emoji} $k'));
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => currentCat = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _wordCtrl,
                    decoration: InputDecoration(
                      hintText: 'أضف كلمة جديدة داخل $currentCat...',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.07),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _addWord(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _addWord, icon: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: words.map((w) {
                    return Chip(
                      label: Text(w),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: words.length > 4
                          ? () {
                              setState(() => words.remove(w));
                              widget.onChanged();
                            }
                          : null,
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoleRevealScreen extends StatefulWidget {
  final List<String> players;
  final String secretWord;
  final Set<int> impostorIndices;
  final String categoryName;
  final CategoryItem categoryItem;
  final bool useTimer;
  final int timerSeconds;
  final void Function(Map<String, int>) onRoundFinished;

  const RoleRevealScreen({
    super.key,
    required this.players,
    required this.secretWord,
    required this.impostorIndices,
    required this.categoryName,
    required this.categoryItem,
    required this.useTimer,
    required this.timerSeconds,
    required this.onRoundFinished,
  });

  @override
  State<RoleRevealScreen> createState() => _RoleRevealScreenState();
}

class _RoleRevealScreenState extends State<RoleRevealScreen> {
  int currentIndex = 0;
  bool isRevealed = false;

  void _nextStep() {
    if (!isRevealed) {
      setState(() => isRevealed = true);
    } else if (currentIndex + 1 < widget.players.length) {
      setState(() {
        currentIndex++;
        isRevealed = false;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DiscussionScreen(
            players: widget.players,
            secretWord: widget.secretWord,
            impostorIndices: widget.impostorIndices,
            categoryName: widget.categoryName,
            categoryItem: widget.categoryItem,
            useTimer: widget.useTimer,
            timerSeconds: widget.timerSeconds,
            onRoundFinished: widget.onRoundFinished,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayer = widget.players[currentIndex];
    final isImpostor = widget.impostorIndices.contains(currentIndex);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('${widget.categoryItem.emoji} ${widget.categoryName}'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isRevealed ? 'دورك يا' : 'أعطِ الهاتف إلى',
              style: const TextStyle(fontSize: 20, color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              currentPlayer,
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFFB388FF)),
            ),
            const SizedBox(height: 28),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: isRevealed
                  ? Container(
                      key: const ValueKey('revealed'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isImpostor
                              ? [const Color(0xFFD32F2F), const Color(0xFF880E4F)]
                              : [const Color(0xFF00897B), const Color(0xFF1B5E20)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Text(isImpostor ? '🕵️‍♂️' : widget.categoryItem.emoji, style: const TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text(
                            isImpostor
                                ? 'أنت برا السالفة!\nحاول تفهم الموضوع من أسئلتهم بدون ما يكشفوك.'
                                : 'الكلمة السرية هي:\n${widget.secretWord}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      key: const ValueKey('hidden'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.visibility_off_rounded, size: 52, color: Colors.white54),
                          SizedBox(height: 12),
                          Text('اضغط بالأسفل لكشف دورك سراً', style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isRevealed ? Colors.teal : const Color(0xFF7C4DFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  isRevealed ? 'فهمت، اخفِ الشاشة' : 'اكشف دوري',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscussionScreen extends StatefulWidget {
  final List<String> players;
  final String secretWord;
  final Set<int> impostorIndices;
  final String categoryName;
  final CategoryItem categoryItem;
  final bool useTimer;
  final int timerSeconds;
  final void Function(Map<String, int>) onRoundFinished;

  const DiscussionScreen({
    super.key,
    required this.players,
    required this.secretWord,
    required this.impostorIndices,
    required this.categoryName,
    required this.categoryItem,
    required this.useTimer,
    required this.timerSeconds,
    required this.onRoundFinished,
  });

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  late String asker;
  late String target;
  late int remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    remaining = widget.timerSeconds;
    _pickPair();
    if (widget.useTimer) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (remaining > 0) {
          setState(() => remaining--);
        } else {
          t.cancel();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pickPair() {
    final shuffled = List<String>.from(widget.players)..shuffle();
    setState(() {
      asker = shuffled[0];
      target = shuffled[1];
    });
  }

  void _goToVoting() {
    _timer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VotingScreen(
          players: widget.players,
          secretWord: widget.secretWord,
          impostorIndices: widget.impostorIndices,
          categoryItem: widget.categoryItem,
          onRoundFinished: widget.onRoundFinished,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mins = (remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('💬 وقت الأسئلة'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.useTimer)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: remaining <= 15 ? Colors.red.withOpacity(0.25) : Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '⏱️ $mins:$secs',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: remaining <= 15 ? Colors.redAccent : Colors.amber,
                  ),
                ),
              ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  const Text('دور السؤال الآن:', style: TextStyle(color: Colors.white60, fontSize: 16)),
                  const SizedBox(height: 14),
                  Text(asker, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF40C4FF))),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('يسأل 👇', style: TextStyle(fontSize: 18)),
                  ),
                  Text(target, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFFFAB40))),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _pickPair,
              icon: const Icon(Icons.shuffle_rounded),
              label: const Text('سؤال عشوائي آخر'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _goToVoting,
                icon: const Icon(Icons.how_to_vote_rounded),
                label: const Text('ابدأ التصويت', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VotingScreen extends StatefulWidget {
  final List<String> players;
  final String secretWord;
  final Set<int> impostorIndices;
  final CategoryItem categoryItem;
  final void Function(Map<String, int>) onRoundFinished;

  const VotingScreen({
    super.key,
    required this.players,
    required this.secretWord,
    required this.impostorIndices,
    required this.categoryItem,
    required this.onRoundFinished,
  });

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  int voterIndex = 0;
  final Map<String, int> votesReceived = {};
  final Map<String, int> roundPoints = {};
  bool votingDone = false;
  String? impostorGuessedWord;
  late List<String> guessOptions;

  @override
  void initState() {
    super.initState();
    for (final p in widget.players) {
      votesReceived[p] = 0;
      roundPoints[p] = 0;
    }
    final others = widget.categoryItem.words.where((w) => w != widget.secretWord).toList()..shuffle();
    guessOptions = [widget.secretWord, ...others.take(5)]..shuffle();
  }

  void _castVote(int suspectIndex) {
    final suspectName = widget.players[suspectIndex];
    votesReceived[suspectName] = (votesReceived[suspectName] ?? 0) + 1;

    if (!widget.impostorIndices.contains(voterIndex) && widget.impostorIndices.contains(suspectIndex)) {
      final voterName = widget.players[voterIndex];
      roundPoints[voterName] = (roundPoints[voterName] ?? 0) + 100;
    }

    if (voterIndex + 1 < widget.players.length) {
      setState(() => voterIndex++);
    } else {
      for (final impIdx in widget.impostorIndices) {
        final impName = widget.players[impIdx];
        if ((votesReceived[impName] ?? 0) < (widget.players.length / 2)) {
          roundPoints[impName] = (roundPoints[impName] ?? 0) + 100;
        }
      }
      setState(() => votingDone = true);
    }
  }

  void _selectImpostorGuess(String word) {
    if (impostorGuessedWord != null) return;
    setState(() {
      impostorGuessedWord = word;
      if (word == widget.secretWord) {
        for (final impIdx in widget.impostorIndices) {
          final impName = widget.players[impIdx];
          roundPoints[impName] = (roundPoints[impName] ?? 0) + 100;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!votingDone) {
      final voter = widget.players[voterIndex];
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('🗳️ التصويت السري'), centerTitle: true),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('دور التصويت: $voter', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFB388FF))),
              const SizedBox(height: 6),
              const Text('اختر الشخص الذي تشك أنه برا السالفة:', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: widget.players.length,
                  itemBuilder: (context, idx) {
                    if (idx == voterIndex) return const SizedBox.shrink();
                    final suspect = widget.players[idx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ElevatedButton(
                        onPressed: () => _castVote(idx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.08),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(suspect, style: const TextStyle(fontSize: 18)),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    final impostorNames = widget.impostorIndices.map((i) => widget.players[i]).join(' و ');

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('🎉 نتيجة الجولة'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Column(
                children: [
                  const Text('اللي كان برا السالفة:', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 6),
                  Text('🕵️‍♂️ $impostorNames', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'فرصة $impostorNames لتخمين الكلمة (+100 نقطة):',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: guessOptions.map((word) {
                Color? bg;
                if (impostorGuessedWord != null) {
                  if (word == widget.secretWord) {
                    bg = Colors.green;
                  } else if (word == impostorGuessedWord) {
                    bg = Colors.red;
                  }
                }
                return ElevatedButton(
                  onPressed: () => _selectImpostorGuess(word),
                  style: ElevatedButton.styleFrom(backgroundColor: bg),
                  child: Text(word),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerRight,
              child: Text('نقاط هذه الجولة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: widget.players.map((p) {
                  final pts = roundPoints[p] ?? 0;
                  return ListTile(
                    dense: true,
                    title: Text(p),
                    trailing: Text('+$pts نقطة', style: TextStyle(color: pts > 0 ? Colors.greenAccent : Colors.white54, fontWeight: FontWeight.bold)),
                  );
                }).toList(),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onRoundFinished(roundPoints);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C4DFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('حفظ النقاط والعودة للرئيسية', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}