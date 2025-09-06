import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../learn/topic_learn_screen.dart';

class ReviewScreen extends StatefulWidget {


  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<dynamic> data;
  late List<dynamic> items;
  late String userId;

  final TextEditingController _wordCountController = TextEditingController();
  int wordCount = 3;

  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  final List<Color> colors = [
    Colors.red,
    Colors.deepOrangeAccent,
    Colors.orangeAccent,
    Colors.lightBlue,
    Colors.green,
    Colors.grey
  ];
  final double maxBarHeight = 300.0;

  int Count_Word = 0;

  @override
  void initState() {
    super.initState();
    loadData();
    loadDataFromDevice();
    data=[];
    userId = 'user123';
  }

  Future<void> loadDataFromDevice() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/data.json'; // giả sử tên file bạn lưu

      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        setState(() {
          data = jsonData;
          Count_Word = totalCountWords();
        });
      } else {
        // file chưa tồn tại => xử lý nếu cần, ví dụ load mặc định từ assets hoặc thông báo lỗi
        print("File data.json chưa tồn tại trên thiết bị");
      }
    } catch (e) {
      print("Lỗi khi đọc file: $e");
    }
  }

  Future<void> loadData() async {
    final jsonString = await rootBundle.loadString('assets/data/vocabulary.json');
    final jsonData = jsonDecode(jsonString);

    setState(() {
      items = jsonData;
      Count_Word = totalCountWords();
    });
  }

  // tính từ của từng level
  int countUniqueWordsByLevel(String levelToCount) {
    var user = data.firstWhere((u) => u['id'] == userId, orElse: () => null);
    if (user == null || user['learning_history'] == null) return 0;

    Set<String> uniqueWords = {}; // tạo tập hợp để lưu từ duy nhất
    for (var entry in user['learning_history']) {
      if (entry['words'] != null) {
        for (var word in entry['words']) {
          if (word['level'] == levelToCount) {
            uniqueWords.add(word['word']); // thêm từ vào set, tự động loại trùng
          }
        }
      }
    }
    return uniqueWords.length; // trả về số từ không trùng
  }


  // tính tổng số từ
  int totalCountWords() {
    int total = 0;
    for (var level in levels) {
      total += countUniqueWordsByLevel(level);
    }
    return total;
  }


  Map<String, int> get wordCountsByLevel {
    if (data == null) return {};
    return {
      for (var level in levels) level: countUniqueWordsByLevel(level),
    };
  }

  int get maxCount {
    if (wordCountsByLevel.isEmpty) return 1;
    return wordCountsByLevel.values.reduce(max);
  }



  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("preview_screen_label".tr()),
        backgroundColor: Colors.green[600],
        centerTitle: true,
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),

          // Biểu đồ
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(levels.length, (index) {
                String level = levels[index];
                int count = wordCountsByLevel[level] ?? 0;
                double height = maxCount > 0 ? (count / maxCount) * maxBarHeight : 0;

                return _buildBar("$count" + " " + "word".tr(), height, colors[index], "$level");
              }),
            ),
          ),
          const SizedBox(height: 20),

          // nhập số lượng từ
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: TextField(
              controller: _wordCountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "number_of_words_to_review".tr(),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  wordCount = int.tryParse(value) ?? 3;
                });
              },
            ),
          ),
          const SizedBox(height: 20),



          // text
          Text(
              "you_have_learned".tr() + " " + "${Count_Word}" + " " + "word".tr(),
              style: TextStyle(fontSize: 20)),
          Text(
              "review_now_to_remember_longer!".tr(),
              style: TextStyle(fontSize: 20)),

          const SizedBox(height: 30),

          // nút ôn tập
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TopicLearnScreens(items: items, index: -1, wordCount: wordCount), // Truyền cả items và index
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
            ),
            child: Text(
              "review_now_button".tr(),
              style: TextStyle(fontSize: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }


  // vẽ mô hình
  Widget _buildBar(String label, double height, Color color, String levelLabel) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        Container(
          width: 50,
          height: height,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        ),
        const SizedBox(height: 10),
        Text(levelLabel, style: const TextStyle(fontSize: 18, color: Colors.black)),
      ],
    );
  }
}