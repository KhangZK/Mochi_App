import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/result_bottom_sheet.dart';

class Listen_QuizScreen extends StatefulWidget {
  final Map<String, dynamic> word;
  final List<dynamic> items;

  const Listen_QuizScreen({
    super.key,
    required this.word,
    required this.items,
  });



  @override
  State<Listen_QuizScreen> createState() => _ListenAndQuizPageState();
}

class _ListenAndQuizPageState extends State<Listen_QuizScreen>
{
  // loa
  final AudioPlayer _audioPlayer = AudioPlayer();
  void _playSound() async {
    await _audioPlayer.setVolume(0.8);
    await _audioPlayer.play( AssetSource(widget.word['sound'].replaceFirst('assets/', '')));
  }

  // kt

  String? selectedAnswer;
  bool checked = false;
  late bool? isCorrect;
  late String correctAnswer;
  late String word1 = '';
  late String word2 = '';
  late List<dynamic> options;


  String getRandomMeaningExcluding(String exclude) {
    final random = Random();
    String result;
    do {
      int index = random.nextInt(widget.items.length);
      int rindex = random.nextInt(widget.items[index]['words'].length);
      result = widget.items[index]['words'][rindex]['meaning'];
    } while (result == exclude && result == correctAnswer);
    return result;
  }

  @override
  void initState() {
    super.initState();

    _playSound();
    correctAnswer = widget.word['meaning'];
    word1 = getRandomMeaningExcluding('');
    word2 = getRandomMeaningExcluding(word1);

    options = [widget.word['meaning'], word1, word2];
    options.shuffle();
  }



  void checkSelectedAnswer() {
    if(selectedAnswer != null)
    {
      if (!checked) {
        // khi bấm kiểm tra lần đầu
        setState(() {
          checked = true;
        });

        // hiển thị dialogs
        bool isCorrect = selectedAnswer == correctAnswer;

        print("selectedAnswer ${selectedAnswer} ");

        print("correctAnswer ${correctAnswer} ");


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



      } else {
        setState(() {
          selectedAnswer = null;
          checked = false;
        });
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(


      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              SizedBox(height: 100),
              Text(
                "listen_and_choose_the_meaning_of_the_word".tr(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.black54,
                ),
              ),

              // nút loa
              Container(
                margin: EdgeInsets.only(top: 30),
                child:  ElevatedButton(
                  onPressed: _playSound,
                  style: ElevatedButton.styleFrom(
                    shape: CircleBorder(),
                    padding: EdgeInsets.all(20),
                    backgroundColor: Colors.blue,
                  ),
                  child: Icon(Icons.volume_up, size: 30, color: Colors.white), // icon hoặc text
                ),
              ),

              // Chọn đáp án
              const SizedBox(height: 20),
              // các câu trả lời
              Column(
                children: options.map((option) {
                  // xử lí boder
                  Color borderColor = Colors.grey;
                  if (!checked && selectedAnswer == option) {
                    borderColor = Colors.yellow;
                  }
                  else if (checked) {
                    if (option == correctAnswer) {
                      borderColor = Colors.green;
                    } else if (option == selectedAnswer && selectedAnswer != correctAnswer) {
                      borderColor = Colors.red;
                    } else {
                      borderColor = Colors.grey;
                    }
                  }

                  return InkWell(
                    onTap: checked ? null : () {
                      setState(() {
                        selectedAnswer = option;
                      });
                    },

                    // các câu trả lời
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor, width: 3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                      constraints: BoxConstraints(minHeight: 60),
                      padding: EdgeInsets.all(12),
                      child: Text(
                        option,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                            fontSize: 24),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),


              // nút kiểm tra

              Container(
                width: 300,
                height: 60,
                margin: EdgeInsets.only(top: 20),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: checkSelectedAnswer,
                  child: Text(
                    "check_button".tr(),
                    style:TextStyle(
                        color: Colors.white,
                        fontSize: 25

                    ),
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