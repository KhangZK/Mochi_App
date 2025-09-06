import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'package:mochi_vocab_fake_demo/screens/learn/random/fill_in_blank_screen.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/flaskcard_screen.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/listen_and_quiz_screen.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/listen_and_write_screen.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/quiz_screen.dart';

class TopicLearnScreens extends StatefulWidget {
  final int index;
  final List<dynamic> items;
  final int wordCount;
  const TopicLearnScreens({
    super.key,
    required this.index,
    required this.items,
    required this.wordCount,
  });

  @override
  State<TopicLearnScreens> createState() => RedirectScreenState();
}

class RedirectScreenState extends State<TopicLearnScreens> {
  late List<dynamic> data;
  late final int wordCount;
  List<Map<String, dynamic>> sortedReviewWords = [];
  int currentReviewIndex = 0;


  Future<void> initJsonFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/data.json');

    if (!(await file.exists())) {
      final jsonString = await rootBundle.loadString('assets/data/data.json');
      await file.writeAsString(jsonString);
    }
  }

  // lấy data từ thiết bị
  Future<void> loadData() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/data.json');
    final jsonString = await file.readAsString();
    final jsonData = jsonDecode(jsonString);
    setState(() {
      data = jsonData;
    });
  }

  List<int> learnedIndexes = [];
  List<Map<String, int>> learnedIndexes1 = [];
  List<Map<String, dynamic>> words = [];

  // lấy level của từ từ file json để thêm lưu vô file
  String getLevelForWord(String targetWord, List<dynamic> items) {
    for (var item in items) {
      for (var word in item["words"]) {
        if (word["word"] == targetWord) {
          return word["level"];
        }
      }
    }
    return "A1";
  }

  // lưu thêm từ vô file thiết bị
  Future<void> appendLearningHistory(String userId, Map<String, dynamic> newEntry) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/data.json');

    List<dynamic> fileData = [];
    if (await file.exists()) {
      final content = await file.readAsString();
      if (content.isNotEmpty) {
        fileData = json.decode(content);
      }
    }

    bool userFound = false;
    for (var user in fileData) {
      if (user['id'] == userId) {
        user['learning_history'].add(newEntry);
        userFound = true;
        break;
      }
    }

    if (!userFound) {
      fileData.add({
        'id': userId,
        'learning_history': [newEntry]
      });
    }

    await file.writeAsString(JsonEncoder.withIndent('  ').convert(fileData));
  }

  // lưu List vô words
  void saveExample(List<Map<String, dynamic>> words, String type) async {
    if (words.isEmpty) return;

    DateTime now = DateTime.now();
    String date = "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    String time = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
    Map<String, dynamic> newEntry;

    if(type == "learning")
      newEntry = {
        "type": "learning",
        "topic": widget.items[widget.index]['topic'],
        "date": date,
        "time": time,
        "words": words
      };
    else
      newEntry = {
        "type": "review",
        "date": date,
        "time": time,
        "words": words
      };

    await appendLearningHistory("user123", newEntry);
  }

  // hàm tính tỉ lệ sai của từ
  Future<void> prepareReviewWords() async {

    //  đọc file data.json chứa dữ liệu học của người dùng.
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/data.json');

    if (!(await file.exists())) return;

    final content = await file.readAsString();
    final data = jsonDecode(content);

    // thống kê số lần làm và số lỗi
    Map<String, int> totalAttempts = {};
    Map<String, int> totalErrors = {};

    for (var user in data) {
      if (user['id'] == 'user123' && user.containsKey('learning_history')) {
        for (var session in user['learning_history']) {
          if (session['type'] == 'review') {
            for (var wordEntry in session['words']) {
              String word = wordEntry['word'];
              Map<String, dynamic> review = wordEntry['review'];

              totalAttempts[word] = (totalAttempts[word] ?? 0) + review.length;
              review.forEach((key, result) {
                if (result == false) {
                  totalErrors[word] = (totalErrors[word] ?? 0) + 1;
                }
              });
            }
          }
        }
      }
    }


    // tính errorRate và gom lại danh sách
    List<Map<String, dynamic>> allWords = [];
    for (int topicIndex = 0; topicIndex < widget.items.length; topicIndex++) {
      for (int wordIndex = 0; wordIndex < widget.items[topicIndex]['words'].length; wordIndex++) {
        final word = widget.items[topicIndex]['words'][wordIndex];
        final wordText = word['word'];
        final errors = totalErrors[wordText] ?? 0;
        final attempts = totalAttempts[wordText] ?? 1; // tránh chia 0
        final errorRate = errors / attempts;

        allWords.add({
          'topic': topicIndex,
          'index': wordIndex,
          'word': word,
          'errorRate': errorRate,
        });
      }
    }

    // tính tỷ lệ sai cho từng từ, và thêm vào allWords
    allWords.sort((a, b) => b['errorRate'].compareTo(a['errorRate']));

    sortedReviewWords = allWords;

    // in từ sai và ti le
    for (var entry in sortedReviewWords) {
      print('word: ${entry['word']['word']}, errorRate: ${entry['errorRate']}');
    }
  }



  // xử lí học từ mới
  void goToNextWord() async {
    if (learnedIndexes.length >= widget.wordCount) {
      saveExample(words, "learning");
      // words.clear();
      Navigator.pop(context);
      return;
    }

    int rindex;
    do {
      rindex = Random().nextInt(widget.items[widget.index]['words'].length);
    } while (learnedIndexes.contains(rindex));

    learnedIndexes.add(rindex);
    final word = widget.items[widget.index]['words'][rindex];

    await Navigator.push(context, MaterialPageRoute(builder: (_) => FlashcardScreen(word: word)));
    final resultListen_QuizScreen = await Navigator.push(context, MaterialPageRoute(builder: (_) => Listen_QuizScreen(word: word, items: widget.items)));
    final resultFillInBlankScreen = await Navigator.push(context, MaterialPageRoute(builder: (_) => FillInBlankScreen(word: word)));
    final resultListeningScreen = await Navigator.push(context, MaterialPageRoute(builder: (_) => ListeningScreen(word: word)));
    final resultQuizScreen = await Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(word: word)));

    Map<String, dynamic> review = {};

    if (resultListeningScreen != null) review["listening_write"] = resultListeningScreen;
    if (resultQuizScreen != null) review["quiz"] = resultQuizScreen;
    if (resultFillInBlankScreen != null) review["fillInBlank"] = resultFillInBlankScreen;
    if (resultListen_QuizScreen != null) review["listening_quiz"] = resultListen_QuizScreen;

    Map<String, dynamic> NowWord = {
      "word": word['word'],
      "level": getLevelForWord(word['word'], widget.items),
      "review": review
    };

    words.add(NowWord);
    goToNextWord();
  }

  // xử lí ôn tập
  void reviewGoToNextWord({Set<int>? triedTopics}) async {
    if (sortedReviewWords.isEmpty) {
      await prepareReviewWords();
    }


    if (learnedIndexes1.length >= widget.wordCount || currentReviewIndex >= sortedReviewWords.length) {
      saveExample(words, "review");
      // words.clear();
      Navigator.pop(context);
      return;
    }

    final current = sortedReviewWords[currentReviewIndex++];
    final word = current['word'];
    final topic = current['topic'];
    final index = current['index'];

    if (learnedIndexes1.any((e) => e['topic'] == topic && e['index'] == index)) {
      reviewGoToNextWord();
      return;
    }

    learnedIndexes1.add({'topic': topic, 'index': index});

    List<Map<String, dynamic>> reviewScreens = [
      {"builder": () => Listen_QuizScreen(word: word, items: widget.items), "type": "listening_quiz"},
      {"builder": () => FillInBlankScreen(word: word), "type": "fillInBlank"},
      {"builder": () => ListeningScreen(word: word), "type": "listening_write"},
      {"builder": () => QuizScreen(word: word), "type": "quiz"},
    ];

    reviewScreens.shuffle();

    List<Map<String, dynamic>> selectedScreens = reviewScreens.take(2).toList();

    Map<String, dynamic> review = {};

    for (var screenInfo in selectedScreens) {
      final screen = screenInfo["builder"]();
      final type = screenInfo["type"];
      final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

      if (result != null) {
        review[type] = result;
      }
    }


    Map<String, dynamic> NowWord = {
      "word": word['word'],
      "level": getLevelForWord(word['word'], widget.items),
      "review": review
    };

    words.add(NowWord);


    reviewGoToNextWord(triedTopics: triedTopics);
  }

  @override
  void initState() {
    super.initState();

    initJsonFile().then((_) {
      loadData();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.index == -1) {
          prepareReviewWords().then((_) => reviewGoToNextWord());
        } else {
          goToNextWord();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              "Đang chuẩn bị bài học...",
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}