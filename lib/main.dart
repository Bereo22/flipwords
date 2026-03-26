import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'services/word_manager.dart';
import 'services/sound_manager.dart';
import 'services/tts_manager.dart';
import 'models/word.dart';
import 'screens/language_selection_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlipWords',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'DMSans',
        scaffoldBackgroundColor: const Color(0xFFFCF8E8),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LanguageSelectionScreen(),
        '/learning': (context) => const WordLearningScreen(),
      },
    );
  }
}

class WordLearningScreen extends StatefulWidget {
  const WordLearningScreen({super.key});

  @override
  State<WordLearningScreen> createState() => _WordLearningScreenState();
}

class _WordLearningScreenState extends State<WordLearningScreen>
    with TickerProviderStateMixin {
  final WordManager _wordManager = WordManager();
  final SoundManager _soundManager = SoundManager();
  final TtsManager _ttsManager = TtsManager();

  bool _isLoading = true;
  bool _isTransitioning = false;
  bool _isFlipped = false;
  String _currentFromText = '';
  String _currentToText = '';
  String _fromLang = 'en';
  String _toLang = 'tr';

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.5, 0),
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
    
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
      if (args != null) {
        _fromLang = args['fromLang'] ?? 'en';
        _toLang = args['toLang'] ?? 'tr';
      }
      _initialize();
    }
  }

  Future<void> _initialize() async {
    await _soundManager.init();
    await _ttsManager.init();
    await _wordManager.loadWords(_fromLang, _toLang);
    setState(() {
      if (_wordManager.currentWord != null) {
        _currentFromText = _wordManager.currentWord!.getTranslation(_fromLang);
        _currentToText = _wordManager.currentWord!.getTranslation(_toLang);
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _flipController.dispose();
    _soundManager.dispose();
    _ttsManager.dispose();
    super.dispose();
  }

  Future<void> _handleCorrect() async {
    if (_isTransitioning || !_isFlipped) return;
    setState(() => _isTransitioning = true);
    
    await _soundManager.playCorrectSound();
    await _flipController.reverse();
    await _slideController.forward();
    
    await _wordManager.markAsCorrect();
    if (_wordManager.currentWord != null) {
      setState(() {
        _currentFromText = _wordManager.currentWord!.getTranslation(_fromLang);
        _currentToText = _wordManager.currentWord!.getTranslation(_toLang);
        _isFlipped = false;
      });
    }
    
    _slideController.reset();
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() => _isTransitioning = false);
  }

  Future<void> _handleWrong() async {
    if (_isTransitioning || !_isFlipped) return;
    setState(() => _isTransitioning = true);
    
    await _soundManager.playWrongSound();
    await _flipController.reverse();
    await _slideController.forward();
    
    await _wordManager.markAsWrong();
    if (_wordManager.currentWord != null) {
      setState(() {
        _currentFromText = _wordManager.currentWord!.getTranslation(_fromLang);
        _currentToText = _wordManager.currentWord!.getTranslation(_toLang);
        _isFlipped = false;
      });
    }
    
    _slideController.reset();
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() => _isTransitioning = false);
  }

  Future<void> _handleSwipe(DragEndDetails details) async {
    if (_isTransitioning) return;
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() > 500) {
      _soundManager.playFlipSound();
      if (_isFlipped) {
        await _flipController.reverse();
        setState(() => _isFlipped = false);
      } else {
        await _flipController.forward();
        setState(() => _isFlipped = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFDF7861)),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushReplacementNamed(context, '/');
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: _wordManager.currentWord != null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SwipeFlipCard(
                              fromText: _currentFromText,
                              toText: _currentToText,
                              fromLang: _fromLang,
                              toLang: _toLang,
                              flipAnimation: _flipAnimation,
                              slideAnimation: _slideAnimation,
                              onSwipe: _handleSwipe,
                              onSpeakFrom: () => _ttsManager.speak(_currentFromText, _fromLang),
                              onSpeakTo: () => _ttsManager.speak(_currentToText, _toLang),
                            ),
                            const SizedBox(height: 40),
                            AnswerButtons(
                              onCorrect: _handleCorrect,
                              onWrong: _handleWrong,
                              isEnabled: _isFlipped && !_isTransitioning,
                            ),
                          ],
                        ),
                      )
                    : const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'Tebrikler! Tüm kelimeleri tamamladınız!',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xFF333333),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(
                    Icons.settings,
                    color: Color(0xFFDF7861),
                    size: 28,
                  ),
                  onPressed: () => _showSettingsDialog(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => SettingsDialog(
        wordManager: _wordManager,
        soundManager: _soundManager,
        fromLang: _fromLang,
        toLang: _toLang,
        onReset: () async {
          await _wordManager.resetGame();
          setState(() {
            if (_wordManager.currentWord != null) {
              _currentFromText =
                  _wordManager.currentWord!.getTranslation(_fromLang);
              _currentToText =
                  _wordManager.currentWord!.getTranslation(_toLang);
            }
            _isFlipped = false;
            _isTransitioning = false;
          });
        },
        onWordAdded: () {
          setState(() {
            if (_wordManager.currentWord != null) {
              _currentFromText =
                  _wordManager.currentWord!.getTranslation(_fromLang);
              _currentToText =
                  _wordManager.currentWord!.getTranslation(_toLang);
            }
          });
        },
      ),
    );
  }
}

class SwipeFlipCard extends StatelessWidget {
  final String fromText;
  final String toText;
  final String fromLang;
  final String toLang;
  final Animation<double> flipAnimation;
  final Animation<Offset> slideAnimation;
  final Function(DragEndDetails) onSwipe;
  final VoidCallback onSpeakFrom;
  final VoidCallback onSpeakTo;

  const SwipeFlipCard({
    super.key,
    required this.fromText,
    required this.toText,
    required this.fromLang,
    required this.toLang,
    required this.flipAnimation,
    required this.slideAnimation,
    required this.onSwipe,
    required this.onSpeakFrom,
    required this.onSpeakTo,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: slideAnimation,
      child: GestureDetector(
        onHorizontalDragEnd: onSwipe,
        child: AnimatedBuilder(
          animation: flipAnimation,
          builder: (context, child) {
            final angle = flipAnimation.value * math.pi;
            final isBackVisible = flipAnimation.value > 0.5;
            
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              alignment: Alignment.center,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  minHeight: 250,
                  maxHeight: 400,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4E2D4),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Transform(
                          transform: Matrix4.identity()
                            ..rotateY(isBackVisible ? math.pi : 0),
                          alignment: Alignment.center,
                          child: Text(
                            isBackVisible ? toText : fromText,
                            style: const TextStyle(
                              fontSize: 24,
                              color: Color(0xFF333333),
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Transform(
                        transform: Matrix4.identity()
                          ..rotateY(isBackVisible ? math.pi : 0),
                        alignment: Alignment.center,
                        child: IconButton(
                          icon: const Icon(
                            Icons.volume_up,
                            color: Color(0xFFDF7861),
                            size: 32,
                          ),
                          onPressed: isBackVisible ? onSpeakTo : onSpeakFrom,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AnswerButtons extends StatelessWidget {
  final VoidCallback onCorrect;
  final VoidCallback onWrong;
  final bool isEnabled;

  const AnswerButtons({
    super.key,
    required this.onCorrect,
    required this.onWrong,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: isEnabled ? onCorrect : null,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFD4E2D4),
              borderRadius: BorderRadius.circular(16),
              boxShadow: isEnabled
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                '✓',
                style: TextStyle(
                  fontSize: 40,
                  color: isEnabled
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF2E7D32).withOpacity(0.3),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        GestureDetector(
          onTap: isEnabled ? onWrong : null,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFD4E2D4),
              borderRadius: BorderRadius.circular(16),
              boxShadow: isEnabled
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                '✗',
                style: TextStyle(
                  fontSize: 40,
                  color: isEnabled
                      ? const Color(0xFFC62828)
                      : const Color(0xFFC62828).withOpacity(0.3),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsDialog extends StatefulWidget {
  final WordManager wordManager;
  final SoundManager soundManager;
  final String fromLang;
  final String toLang;
  final VoidCallback onReset;
  final VoidCallback onWordAdded;

  const SettingsDialog({
    super.key,
    required this.wordManager,
    required this.soundManager,
    required this.fromLang,
    required this.toLang,
    required this.onReset,
    required this.onWordAdded,
  });

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.wordManager.getStats();
    final languageNames = {
      'en': 'English',
      'tr': 'Türkçe',
      'es': 'Español',
      'de': 'Deutsch',
      'fr': 'Français',
    };

    return Dialog(
      backgroundColor: const Color(0xFFFCF8E8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFDF7861),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ayarlar',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFFDF7861),
              unselectedLabelColor: const Color(0xFF999999),
              indicatorColor: const Color(0xFFDF7861),
              tabs: const [
                Tab(text: 'İstatistik'),
                Tab(text: 'Kelime Ekle'),
                Tab(text: 'Kelime Listesi'),
                Tab(text: 'Ses'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildStatsTab(stats),
                  _buildAddWordTab(languageNames),
                  _buildWordListTab(),
                  _buildSoundTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsTab(Map<String, int> stats) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatRow(label: 'Doğru Bilinen', value: stats['correct']!),
          const SizedBox(height: 12),
          _StatRow(label: 'Yanlış Bilinen', value: stats['wrong']!),
          const SizedBox(height: 12),
          _StatRow(label: 'Kalan', value: stats['remaining']!),
          const SizedBox(height: 12),
          _StatRow(label: 'Toplam', value: stats['total']!),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Oyunu Sıfırla'),
                  content: const Text(
                      'Tüm ilerleme silinecek. Emin misiniz?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('İptal'),
                    ),
                    TextButton(
                      onPressed: () {
                        widget.onReset();
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      child: const Text('Sıfırla'),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDF7861),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Oyunu Sıfırla',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddWordTab(Map<String, String> languageNames) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _fromController,
            decoration: InputDecoration(
              labelText: languageNames[widget.fromLang] ?? 'From',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _toController,
            decoration: InputDecoration(
              labelText: languageNames[widget.toLang] ?? 'To',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final from = _fromController.text.trim();
              final to = _toController.text.trim();
              if (from.isNotEmpty && to.isNotEmpty) {
                final success = await widget.wordManager.addCustomWord(from, to);
                if (success) {
                  _fromController.clear();
                  _toController.clear();
                  widget.onWordAdded();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Kelime başarıyla eklendi!')),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Bu kelime zaten mevcut!')),
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDF7861),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Kelime Ekle',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordListTab() {
    return WordListScreen(
      wordManager: widget.wordManager,
      fromLang: widget.fromLang,
      toLang: widget.toLang,
    );
  }

  Widget _buildSoundTab() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ses Efektleri',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Switch(
                value: widget.soundManager.soundEnabled,
                onChanged: (value) {
                  setState(() {
                    widget.soundManager.setSoundEnabled(value);
                  });
                },
                activeColor: const Color(0xFFDF7861),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final int value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFD4E2D4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Color(0xFF333333)),
          ),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFDF7861),
            ),
          ),
        ],
      ),
    );
  }
}

class WordListScreen extends StatefulWidget {
  final WordManager wordManager;
  final String fromLang;
  final String toLang;

  const WordListScreen({
    super.key,
    required this.wordManager,
    required this.fromLang,
    required this.toLang,
  });

  @override
  State<WordListScreen> createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  @override
  Widget build(BuildContext context) {
    final words = widget.wordManager.getAllWordsList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Toplam ${words.length} kelime',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: words.length,
            itemBuilder: (context, index) {
              final word = words[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4E2D4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  title: Text(
                    word.getTranslation(widget.fromLang),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  subtitle: Text(
                    word.getTranslation(widget.toLang),
                    style: const TextStyle(color: Color(0xFF666666)),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFFECB390)),
                        onPressed: () => _showEditDialog(word),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Color(0xFFDF7861)),
                        onPressed: () => _deleteWord(word),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showEditDialog(Word word) {
    final fromController = TextEditingController(
        text: word.getTranslation(widget.fromLang));
    final toController = TextEditingController(
        text: word.getTranslation(widget.toLang));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kelimeyi Düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: fromController,
              decoration: const InputDecoration(labelText: 'From'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: toController,
              decoration: const InputDecoration(labelText: 'To'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              final newFrom = fromController.text.trim();
              final newTo = toController.text.trim();
              if (newFrom.isNotEmpty && newTo.isNotEmpty) {
                final success = await widget.wordManager.updateWord(
                  word,
                  newFrom,
                  newTo,
                );
                if (success) {
                  setState(() {});
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kelime güncellendi!')),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Bu kelime zaten mevcut!')),
                    );
                  }
                }
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _deleteWord(Word word) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kelimeyi Sil'),
        content: Text(
            '${word.getTranslation(widget.fromLang)} - ${word.getTranslation(widget.toLang)} kelimesini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              await widget.wordManager.deleteWord(word);
              setState(() {});
              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kelime silindi!')),
                );
              }
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
