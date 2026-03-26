import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word.dart';

class WordManager {
  List<Word> correctWords = [];
  List<Word> wrongWords = [];
  List<Word> remainingWords = [];
  List<Word> customWords = [];
  
  Word? currentWord;
  String fromLang = 'en';
  String toLang = 'tr';

  String _prefsKey(String base) => '${base}_${fromLang}_$toLang';

  Future<void> loadWords(String from, String to) async {
    try {
      fromLang = from;
      toLang = to;
      
      final prefs = await SharedPreferences.getInstance();
      
      correctWords.clear();
      wrongWords.clear();
      remainingWords.clear();
      customWords.clear();

      final savedCustom = prefs.getString(_prefsKey('customWords'));
      if (savedCustom != null) {
        final List<dynamic> jsonList = json.decode(savedCustom);
        customWords = jsonList.map((e) => Word.fromJson(e)).toList();
      }
      
      final savedRemaining = prefs.getString(_prefsKey('remainingWords'));
      final savedCorrect = prefs.getString(_prefsKey('correctWords'));
      final savedWrong = prefs.getString(_prefsKey('wrongWords'));
      
      if (savedRemaining != null) {
        final List<dynamic> jsonList = json.decode(savedRemaining);
        remainingWords = jsonList.map((e) => Word.fromJson(e)).toList();
      }
      
      if (savedCorrect != null) {
        final List<dynamic> jsonList = json.decode(savedCorrect);
        correctWords = jsonList.map((e) => Word.fromJson(e)).toList();
      }
      
      if (savedWrong != null) {
        final List<dynamic> jsonList = json.decode(savedWrong);
        wrongWords = jsonList.map((e) => Word.fromJson(e)).toList();
      }
      
      if (remainingWords.isEmpty && wrongWords.isEmpty && correctWords.isEmpty) {
        final String content = await rootBundle.loadString('assets/words_multilingual.json');
        final List<dynamic> jsonList = json.decode(content);
        
        final Set<int> seenIds = {};
        remainingWords = [];
        
        for (var item in jsonList) {
          final word = Word.fromJson(item);
          if (!seenIds.contains(word.id)) {
            seenIds.add(word.id);
            remainingWords.add(word);
          }
        }
        
        if (customWords.isNotEmpty) {
          for (var customWord in customWords) {
            if (!seenIds.contains(customWord.id)) {
              seenIds.add(customWord.id);
              remainingWords.add(customWord);
            }
          }
        }
        
        remainingWords.shuffle(Random());
        await saveProgress();
      }
      
      currentWord = remainingWords.isNotEmpty ? remainingWords.first : null;
    } catch (e) {
      print('Error loading words: $e');
    }
  }

  Future<void> saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString(_prefsKey('remainingWords'), 
          json.encode(remainingWords.map((w) => w.toJson()).toList()));
      await prefs.setString(_prefsKey('correctWords'), 
          json.encode(correctWords.map((w) => w.toJson()).toList()));
      await prefs.setString(_prefsKey('wrongWords'), 
          json.encode(wrongWords.map((w) => w.toJson()).toList()));
      await prefs.setString(_prefsKey('customWords'), 
          json.encode(customWords.map((w) => w.toJson()).toList()));
    } catch (e) {
      print('Error saving progress: $e');
    }
  }

  Future<Word?> nextWord() async {
    if (remainingWords.isEmpty) {
      if (wrongWords.isNotEmpty) {
        remainingWords = List.from(wrongWords);
        remainingWords.shuffle(Random());
        wrongWords.clear();
      } else {
        return null;
      }
    }
    
    currentWord = remainingWords.isNotEmpty ? remainingWords.first : null;
    await saveProgress();
    return currentWord;
  }

  Future<void> markAsCorrect() async {
    if (currentWord != null && remainingWords.isNotEmpty) {
      correctWords.add(remainingWords.removeAt(0));
      await nextWord();
    }
  }

  Future<void> markAsWrong() async {
    if (currentWord != null && remainingWords.isNotEmpty) {
      wrongWords.add(remainingWords.removeAt(0));
      await nextWord();
    }
  }

  Future<bool> addCustomWord(String fromText, String toText) async {
    if (fromText.isEmpty || toText.isEmpty) return false;
    
    final allWords = [...correctWords, ...wrongWords, ...remainingWords, ...customWords];
    
    int maxId = 0;
    for (var word in allWords) {
      if (word.id > maxId) maxId = word.id;
    }
    
    final newId = maxId + 1;
    
    final newWord = Word(
      id: newId,
      en: fromLang == 'en' ? fromText : (toLang == 'en' ? toText : ''),
      tr: fromLang == 'tr' ? fromText : (toLang == 'tr' ? toText : ''),
      es: fromLang == 'es' ? fromText : (toLang == 'es' ? toText : ''),
      de: fromLang == 'de' ? fromText : (toLang == 'de' ? toText : ''),
      fr: fromLang == 'fr' ? fromText : (toLang == 'fr' ? toText : ''),
    );
    
    for (var word in allWords) {
      if (word.getTranslation(fromLang).toLowerCase() == fromText.toLowerCase() &&
          word.getTranslation(toLang).toLowerCase() == toText.toLowerCase()) {
        return false;
      }
    }
    
    customWords.add(newWord);
    remainingWords.add(newWord);
    remainingWords.shuffle(Random());
    
    await saveProgress();
    if (currentWord == null) {
      currentWord = remainingWords.isNotEmpty ? remainingWords.first : null;
    }
    return true;
  }

  List<Word> getAllWordsList() {
    final allWords = <Word>[];
    final Set<int> seenIds = {};
    
    for (var wordList in [customWords, correctWords, wrongWords, remainingWords]) {
      for (var word in wordList) {
        if (!seenIds.contains(word.id)) {
          seenIds.add(word.id);
          allWords.add(word);
        }
      }
    }
    
    allWords.sort((a, b) => a.getTranslation(fromLang).toLowerCase()
        .compareTo(b.getTranslation(fromLang).toLowerCase()));
    return allWords;
  }

  Future<bool> updateWord(Word oldWord, String newFromText, String newToText) async {
    if (newFromText.isEmpty || newToText.isEmpty) return false;
    
    final allWords = [...correctWords, ...wrongWords, ...remainingWords, ...customWords];
    
    for (var word in allWords) {
      if (word.id != oldWord.id) {
        if (word.getTranslation(fromLang).toLowerCase() == newFromText.toLowerCase() &&
            word.getTranslation(toLang).toLowerCase() == newToText.toLowerCase()) {
          return false;
        }
      }
    }
    
    final newWord = Word(
      id: oldWord.id,
      en: fromLang == 'en' ? newFromText : (toLang == 'en' ? newToText : oldWord.en),
      tr: fromLang == 'tr' ? newFromText : (toLang == 'tr' ? newToText : oldWord.tr),
      es: fromLang == 'es' ? newFromText : (toLang == 'es' ? newToText : oldWord.es),
      de: fromLang == 'de' ? newFromText : (toLang == 'de' ? newToText : oldWord.de),
      fr: fromLang == 'fr' ? newFromText : (toLang == 'fr' ? newToText : oldWord.fr),
    );
    
    bool updated = false;
    for (int i = 0; i < customWords.length; i++) {
      if (customWords[i].id == oldWord.id) {
        customWords[i] = newWord;
        updated = true;
        break;
      }
    }
    
    for (int i = 0; i < correctWords.length; i++) {
      if (correctWords[i].id == oldWord.id) {
        correctWords[i] = newWord;
        updated = true;
        break;
      }
    }
    
    for (int i = 0; i < wrongWords.length; i++) {
      if (wrongWords[i].id == oldWord.id) {
        wrongWords[i] = newWord;
        updated = true;
        break;
      }
    }
    
    for (int i = 0; i < remainingWords.length; i++) {
      if (remainingWords[i].id == oldWord.id) {
        remainingWords[i] = newWord;
        updated = true;
        break;
      }
    }
    
    if (updated) {
      await saveProgress();
      if (currentWord?.id == oldWord.id) {
        currentWord = newWord;
      }
    }
    
    return updated;
  }

  Future<bool> deleteWord(Word word) async {
    bool deleted = false;
    
    final customBefore = customWords.length;
    customWords.removeWhere((w) => w.id == word.id);
    deleted = customWords.length < customBefore;
    
    final correctBefore = correctWords.length;
    correctWords.removeWhere((w) => w.id == word.id);
    deleted = correctWords.length < correctBefore || deleted;
    
    final wrongBefore = wrongWords.length;
    wrongWords.removeWhere((w) => w.id == word.id);
    deleted = wrongWords.length < wrongBefore || deleted;
    
    final remainingBefore = remainingWords.length;
    remainingWords.removeWhere((w) => w.id == word.id);
    deleted = remainingWords.length < remainingBefore || deleted;
    
    if (deleted) {
      await saveProgress();
      if (currentWord?.id == word.id) {
        await nextWord();
      }
    }
    
    return deleted;
  }

  Future<void> resetGame() async {
    correctWords.clear();
    wrongWords.clear();
    remainingWords.clear();
    currentWord = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey('correctWords'));
    await prefs.remove(_prefsKey('wrongWords'));
    await prefs.remove(_prefsKey('remainingWords'));
    
    await loadWords(fromLang, toLang);
  }

  Map<String, int> getStats() {
    return {
      'correct': correctWords.length,
      'wrong': wrongWords.length,
      'remaining': remainingWords.length,
      'total': correctWords.length + wrongWords.length + remainingWords.length,
    };
  }
}
