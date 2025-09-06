import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class HistoryScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return history();
  }
}

class history extends State<HistoryScreen> {
  late List<dynamic> data;

  // xem file data ở đây /data/data/com.example.motngaymetmoi/app_flutter/data.json

  @override
  void initState() {
    super.initState();
    loadDataFromDevice();
    data = [];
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
        });
      } else {
        // file chưa tồn tại => xử lý nếu cần, ví dụ load mặc định từ assets hoặc thông báo lỗi
        print("File data.json chưa tồn tại trên thiết bị");
      }
    } catch (e) {
      print("Lỗi khi đọc file: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final learningHistory =
        (data.isNotEmpty && data[0]['learning_history'] != null)
            ? List.from(data[0]['learning_history'].reversed)
            : [];

    return Scaffold(
      appBar: AppBar(
        title: Text("learning_history".tr()),
        backgroundColor: Colors.green[600],
        centerTitle: true,
      ),

      body: SafeArea(
        child:
            learningHistory.isEmpty
                ? Center(
                  child: Text(
                    "you_have_not_had_any_review_yet".tr(),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ) // nếu chưa có dữ liệu CircularProgressIndicator()
                : ListView.builder(
                  itemCount: learningHistory.length,
                  itemBuilder: (context, index) {
                    final entry = learningHistory[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(entry: entry),
                          ),
                        );
                      },

                      child: Container(
                        padding: EdgeInsets.all(16),
                        margin: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color:
                              entry['type'] == 'learning'
                                  ? Colors.blue[50]
                                  : Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${entry['type']?.toString().toUpperCase() ?? ''}" +
                                  (entry['topic'] != null
                                      ? " - ${entry['topic'].toString().toUpperCase()}"
                                      : ""),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Date: ${entry['date']}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Text(
                              "Time: ${entry['time']}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    // có thể m
                  },
                ),
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final Map entry;

  DetailScreen({required this.entry});

  @override
  Widget build(BuildContext context) {
    final List<dynamic> words = entry['words'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${entry['type'].toString().toUpperCase()} Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor:
            entry['type'] == 'learning' ? Colors.blue : Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView.builder(
          itemCount: words.length,
          itemBuilder: (context, index) {
            final wordEntry = words[index];
            final word = wordEntry['word'];
            final level = wordEntry['level'];
            final review = wordEntry['review'] ?? {};

            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.school, color: Colors.indigo),
                        SizedBox(width: 10),
                        Text(
                          word.toString(),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "Level: $level",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    review.isNotEmpty
                        ? Wrap(
                          spacing: 10, // khoảng cách ngang giữa các chip
                          runSpacing: 8, // khoảng cách dọc giữa các dòng
                          children:
                              review.entries.map<Widget>((e) {
                                return Chip(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  avatar: Icon(
                                    e.value ? Icons.check_circle : Icons.cancel,
                                    color: e.value ? Colors.green : Colors.red,
                                    size: 18,
                                  ),
                                  label: Text(
                                    "${e.key.replaceAll('_', ' ')}: ${e.value ? 'Đúng' : 'Sai'}",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  backgroundColor:
                                      e.value
                                          ? Colors.green[50]
                                          : Colors.red[50],
                                );
                              }).toList(),
                        )
                        : Text(
                          "Chưa có dữ liệu kiểm tra",
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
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
