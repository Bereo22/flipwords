import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? selectedFromLang;
  String? selectedToLang;

  final Map<String, Map<String, String>> languages = {
    'en': {'name': 'English', 'flag': '🇬🇧', 'code': 'EN'},
    'tr': {'name': 'Türkçe', 'flag': '🇹🇷', 'code': 'TR'},
    'es': {'name': 'Español', 'flag': '🇪🇸', 'code': 'ES'},
    'de': {'name': 'Deutsch', 'flag': '🇩🇪', 'code': 'DE'},
    'fr': {'name': 'Français', 'flag': '🇫🇷', 'code': 'FR'},
  };

  Widget _flagWidget(String flag, String code) {
    if (kIsWeb) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFDF7861).withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            code,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFDF7861),
              fontFamily: 'DMSans',
            ),
          ),
        ),
      );
    }
    return Text(flag, style: const TextStyle(fontSize: 32));
  }

  void _showLanguagePicker(bool isFromLanguage) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFCF8E8),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.4,
        maxChildSize: 0.7,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isFromLanguage
                    ? 'Hangi dilden öğrenmek istiyorsunuz?'
                    : 'Hangi dile öğrenmek istiyorsunuz?',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                  fontFamily: 'DMSans',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: languages.entries.map((entry) {
                    final langCode = entry.key;
                    final langData = entry.value;
                    final isDisabled = isFromLanguage
                        ? selectedToLang == langCode
                        : selectedFromLang == langCode;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: isDisabled
                              ? null
                              : () {
                                  setState(() {
                                    if (isFromLanguage) {
                                      selectedFromLang = langCode;
                                    } else {
                                      selectedToLang = langCode;
                                    }
                                  });
                                  Navigator.pop(context);
                                },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 20),
                            decoration: BoxDecoration(
                              color: isDisabled
                                  ? const Color(0xFFD4E2D4).withOpacity(0.3)
                                  : const Color(0xFFD4E2D4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                _flagWidget(
                                    langData['flag']!, langData['code']!),
                                const SizedBox(width: 16),
                                Text(
                                  langData['name']!,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'DMSans',
                                    fontWeight: FontWeight.bold,
                                    color: isDisabled
                                        ? Colors.grey
                                        : const Color(0xFF333333),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF8E8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'FlipWords',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFDF7861),
                  fontFamily: 'DMSans',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 64),
              const Text(
                'Hangi dilden',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF333333),
                  fontFamily: 'DMSans',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => _showLanguagePicker(true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 20, horizontal: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4E2D4),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          selectedFromLang != null
                              ? _flagWidget(
                                  languages[selectedFromLang]!['flag']!,
                                  languages[selectedFromLang]!['code']!)
                              : _flagWidget('🌍', '??'),
                          const SizedBox(width: 16),
                          Text(
                            selectedFromLang != null
                                ? languages[selectedFromLang]!['name']!
                                : 'Dil Seçin',
                            style: const TextStyle(
                              fontSize: 18,
                              fontFamily: 'DMSans',
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: Color(0xFFDF7861),
                        size: 32,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Hangi dile',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF333333),
                  fontFamily: 'DMSans',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => _showLanguagePicker(false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 20, horizontal: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4E2D4),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          selectedToLang != null
                              ? _flagWidget(
                                  languages[selectedToLang]!['flag']!,
                                  languages[selectedToLang]!['code']!)
                              : _flagWidget('🌍', '??'),
                          const SizedBox(width: 16),
                          Text(
                            selectedToLang != null
                                ? languages[selectedToLang]!['name']!
                                : 'Dil Seçin',
                            style: const TextStyle(
                              fontSize: 18,
                              fontFamily: 'DMSans',
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: Color(0xFFDF7861),
                        size: 32,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: (selectedFromLang != null &&
                        selectedToLang != null &&
                        selectedFromLang != selectedToLang)
                    ? () {
                        Navigator.pushReplacementNamed(
                          context,
                          '/learning',
                          arguments: {
                            'fromLang': selectedFromLang!,
                            'toLang': selectedToLang!,
                          },
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDF7861),
                  disabledBackgroundColor: const Color(0xFFD4E2D4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Başla',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontFamily: 'DMSans',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
