class Vocabulary {
  final String word;
  final String meaning;
  final String phonetic;
  final String example;
  final String image;
  final String? sound;
  final String level;
  final String wordType;
  final Map<String, dynamic>? quiz; // quiz có thể là null hoặc Map

  Vocabulary({
    required this.word,
    required this.meaning,
    required this.phonetic,
    required this.example,
    required this.image,
    this.sound,
    required this.level,
    required this.wordType,
    this.quiz,
  });

  factory Vocabulary.fromJson(Map<String, dynamic> json) {
    // Xử lý quiz để hỗ trợ cả Map và List
    Map<String, dynamic>? quizData;
    if (json['quiz'] != null) {
      if (json['quiz'] is List && json['quiz'].isNotEmpty) {
        // Nếu quiz là List, lấy phần tử đầu tiên (giả định chỉ có 1 quiz)
        quizData = json['quiz'][0] as Map<String, dynamic>;
      } else if (json['quiz'] is Map) {
        // Nếu quiz là Map, sử dụng trực tiếp
        quizData = json['quiz'] as Map<String, dynamic>;
      }
    }

    return Vocabulary(
      word: json['word'] ?? '',
      meaning: json['meaning'] ?? '',
      phonetic: json['phonetic'] ?? '',
      example: json['example'] ?? '',
      image: json['image'] ?? '',
      sound: json['sound'],
      level: json['level'] ?? '',
      wordType: json['wordType'] ?? '',
      quiz: quizData,
    );
  }
}