class Word {
  final int id;
  final String en;
  final String tr;
  final String es;
  final String de;
  final String fr;

  Word({
    required this.id,
    required this.en,
    required this.tr,
    required this.es,
    required this.de,
    required this.fr,
  });

  String getTranslation(String langCode) {
    switch (langCode) {
      case 'en':
        return en;
      case 'tr':
        return tr;
      case 'es':
        return es;
      case 'de':
        return de;
      case 'fr':
        return fr;
      default:
        return en;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'en': en,
        'tr': tr,
        'es': es,
        'de': de,
        'fr': fr,
      };

  factory Word.fromJson(Map<String, dynamic> json) => Word(
        id: json['id'] as int,
        en: json['en'] as String,
        tr: json['tr'] as String,
        es: json['es'] as String,
        de: json['de'] as String,
        fr: json['fr'] as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Word &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
