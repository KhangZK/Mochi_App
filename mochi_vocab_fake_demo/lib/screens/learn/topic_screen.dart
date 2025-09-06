import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/topic_learn_screen.dart';

class LearnScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => LearnTopic();
}

class LearnTopic extends State<LearnScreen> {
  List<dynamic> items = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final jsonString = await rootBundle.loadString('assets/data/vocabulary.json');
    final jsonData = jsonDecode(jsonString);
    setState(() {
      items = jsonData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Học từ vựng theo chủ đề'),
        backgroundColor: Colors.green[600],
        centerTitle: true,
      ),


      body: SafeArea(
        child: items.isEmpty
            ? Center(child: CircularProgressIndicator())
            : ListView.builder(
          itemCount: items.length >= 10 ? 10 : items.length,
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          itemBuilder: (context, index) {
            final topic = items[index];
            return Card(
              elevation: 4,
              margin: EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TopicLearnScreens(index: index, items: items, wordCount: 3),
                    ),
                  );
                },
                splashColor: Colors.green.withOpacity(0.2),
                highlightColor: Colors.transparent,
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [


                      // Avatar ảnh tròn
                      ClipOval(
                        child: Image.asset(
                          topic["image"],
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(width: 16),



                      // Nội dung chủ đề
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${index + 1}. ${topic["topic"].toString().toUpperCase()}",
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Chủ đề ${topic["meaning"].toString().toLowerCase()}",
                              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),


                      Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}