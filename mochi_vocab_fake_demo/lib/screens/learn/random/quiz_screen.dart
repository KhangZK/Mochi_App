import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/result_bottom_sheet.dart';

class QuizScreen extends StatefulWidget {
  final Map<String, dynamic> word;
  const QuizScreen({super.key, required this.word});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String? selectedAnswer;
  bool checked = false;  // trạng thái đã bấm nút kiểm tra hay chưa

  @override
  Widget build(BuildContext context) {
    List<dynamic> options = widget.word['quiz']['options'];
    String correctAnswer = widget.word['quiz']['answer'];


    void checkSelectedAnswer() {
      if(selectedAnswer != null)
      {
        if (!checked) {
          // khi bấm kiểm tra lần đầu
          setState(() {
            checked = true;
          });

          // hiển thị dialog
          bool isCorrect = selectedAnswer == correctAnswer;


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


    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 80),
            Text(
              "answer_question".tr(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: Colors.black54,
              ),
            ),            // câu hỏi
            SizedBox(height: 30),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: EdgeInsets.all(12),
              constraints: BoxConstraints(
                minHeight: 70,
              ),
              alignment: Alignment.center,
              margin: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              child: Text(
                widget.word['quiz']['question'],
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontSize: 30),
              ),
            ),


            SizedBox(height: 20),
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

            SizedBox(height: 20),

            // nút kt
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
                  checked ? "next_button".tr() : "check_button".tr(),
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
    );
  }
}