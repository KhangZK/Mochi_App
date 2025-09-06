import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:mochi_vocab_fake_demo/screens/learn/random/result_bottom_sheet.dart';

class ListeningScreen extends StatefulWidget {
  final Map<String, dynamic> word;
  const ListeningScreen({super.key, required this.word});

  @override
  State<ListeningScreen> createState() => ListenAndWritePageState();
}

class ListenAndWritePageState extends State<ListeningScreen>
{
  final TextEditingController _controller = TextEditingController();

  final AudioPlayer _audioPlayer = AudioPlayer();

  void _playSound() async {
    await _audioPlayer.setVolume(0.8);
    await _audioPlayer.play( AssetSource(widget.word['sound'].replaceFirst('assets/', '')));
  }

  String correctAnswer = '';


  @override
  void initState() {
    super.initState();
    correctAnswer = widget.word['word'];
    _playSound();
  }

  String userInput = "";
  bool? isCorrect;


  void _checkAnswer() {
    setState(() {
      isCorrect = userInput.trim().toLowerCase() == correctAnswer;
    });

    if (userInput.isNotEmpty) {
      bool isCorrect = (userInput == correctAnswer);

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            textAlign: TextAlign.center,
            "please_enter_answer".tr(),
            style: TextStyle(
                fontSize: 24,
                color: Colors.white
            ),
          ),
          backgroundColor: Colors.green[400],
        ),
      );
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
              SizedBox(height: 80),
              Text(
                "fill_in_the_word_you_hear".tr(),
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

              // Điền từ
              const SizedBox(height: 50),
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  // bình thưởng
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),


                  labelText: "enter_the_word_you_hear".tr(),
                  labelStyle: TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                  ),
                  floatingLabelStyle: TextStyle(
                      color: Colors.green,
                      fontSize: 20
                  ),
                  prefixIcon: const Icon(Icons.edit), // icon bên trái
                  filled: true,
                  fillColor: Colors.grey[100],

                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.green,
                      width: 2.0,
                    ),
                    borderRadius: BorderRadius.circular(12),

                    // sau khi fỏ


                  ),// màu nền
                ),
                onChanged: (value) {
                  setState(() {
                    userInput = value;
                  });
                },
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
                  onPressed: _checkAnswer,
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