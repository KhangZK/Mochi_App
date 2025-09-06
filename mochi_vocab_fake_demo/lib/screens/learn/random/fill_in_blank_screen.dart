import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/result_bottom_sheet.dart';

class FillInBlankScreen extends StatefulWidget {
  final Map<String, dynamic> word;

  FillInBlankScreen({required this.word});

  @override
  State<FillInBlankScreen> createState() => _FillInBlankState();
}
class _FillInBlankState extends State<FillInBlankScreen> {
  late String fullWord;
  late List<String?> hintLetters;
  late List<String> userInput;
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    fullWord = widget.word['word'];
    hintLetters = generateHintList(fullWord);
    userInput = List.filled(fullWord.length, '');

    controller = TextEditingController(text: List.filled(fullWord.length, '').join());
  }

  List<String?> generateHintList(String word) {
    int numHints = (word.length / 5).ceil();
    Set<int> hintIndexes = {};

    while (hintIndexes.length < numHints) {
      int index = (word.length * (hintIndexes.length + 1) / (numHints + 1)).floor();
      hintIndexes.add(index);
    }

    return List.generate(
      word.length,
          (i) => hintIndexes.contains(i) ? word[i] : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              Text(
                'fill_in_the_word'.tr(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.black54,
                ),
              ),
              SizedBox(height: 20),
              Text(
                widget.word['meaning'].toString().toUpperCase(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),



              SizedBox(height: 30),

              // hiển thị ô chữ
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(fullWord.length, (index) {
                  final isHint = hintLetters[index] != null;
                  return Container(
                    width: 20,
                    height: 50,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    child: Text(
                      isHint
                          ? hintLetters[index]!
                          : (userInput[index].isNotEmpty ? userInput[index] : '_'),
                      style: TextStyle(fontSize: 24),
                    ),
                  );
                }),
              ),
              SizedBox(height: 30),

              // TextField nhập đủ ký tự
              TextField(
                controller: controller,
                maxLength: fullWord.length,
                onChanged: (text) {
                  setState(() {
                    // cập nhật từng ký tự nhập vào đúng vị trí userInput
                    for (int i = 0; i < fullWord.length; i++) {
                      if (i < text.length) {
                        userInput[i] = text[i];
                      } else {
                        userInput[i] = '';
                      }
                    }
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "enter".tr() + " " + "${fullWord.length}" + " " + "character".tr(),
                ),
              ),

              SizedBox(height: 20),

              Container(
                width: 300,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    String result = '';
                    for (int i = 0; i < fullWord.length; i++) {
                      // nếu có hint thì lấy hint, ko thì lấy userInput
                      result += hintLetters[i] ?? userInput[i];
                    }

                    bool isCorrect = (result.toLowerCase() == fullWord.toLowerCase());

                    showModalBottomSheet(
                      context: context,
                      isDismissible: false,
                      backgroundColor: isCorrect ? Colors.green[400] : Colors.red[400],
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) => ResultBottomSheet(
                        isCorrect: isCorrect,
                        data: widget.word,
                      ),
                    );

                  },
                  child: Text(
                      "check_button".tr(),
                      style:TextStyle(
                          color: Colors.white,
                          fontSize: 25
                      )


                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}