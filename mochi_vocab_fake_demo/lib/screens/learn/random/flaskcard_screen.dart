import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class FlashcardScreen extends StatefulWidget {

  final Map<String, dynamic> word;
  FlashcardScreen({required this.word});

  @override
  _FlipFlashcardState  createState() => _FlipFlashcardState ();
}




class _FlipFlashcardState  extends State<FlashcardScreen> with SingleTickerProviderStateMixin
{
  late AnimationController _controller;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _playAudio();
    _controller = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
  }

  void _flipCard() {
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // xử lí phát âm
  final AudioPlayer _audioPlayer = AudioPlayer();
  void _playAudio() async {
    await _audioPlayer.setVolume(0.8);
    await _audioPlayer.play( AssetSource(widget.word['sound'].replaceFirst('assets/', '')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(


      body: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 20),

              // thẻ lật
              GestureDetector(
                onTap: _flipCard,

                child: Center(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      double angle = _controller.value * pi;
                      bool isFront = angle < pi / 2;
                      return Transform(
                        transform: Matrix4.rotationY(angle),
                        alignment: Alignment.center,
                        child: isFront ? _buildFront() : _buildBack(),
                      );
                    },
                  ),
                ),
              ),


              // nút phát âm
              Container(
                margin: EdgeInsets.only(top: 30),
                child:  ElevatedButton(
                  onPressed: _playAudio,
                  style: ElevatedButton.styleFrom(
                    shape: CircleBorder(),    // tạo nút hình tròn
                    padding: EdgeInsets.all(20), // kích thước nút (đường kính = padding * 2)
                    backgroundColor: Colors.blue,      // màu nền nút
                  ),
                  child: Icon(Icons.volume_up, size: 30, color: Colors.white), // icon hoặc text
                ),
              ),


              // nút tiếp tục
              Container(
                width: 300,
                height: 60,
                margin: EdgeInsets.only(top: 50),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "next_button".tr(),
                    style:TextStyle(
                        color: Colors.white,
                        fontSize: 25

                    ),
                  ),
                ),
              ),

            ],
          )
      ),
    );
  }

  //mặt trước
  Widget _buildFront() {
    final String rawSentence = widget.word['example'];
    final String targetWord = widget.word['word'];

    String sentence = rawSentence;
    String punctuation = '';

    // kiểm tra và tách dấu câu cuối cùng nếu có
    if (sentence.isNotEmpty && RegExp(r'[.!?]$').hasMatch(sentence)) {
      punctuation = sentence[sentence.length - 1];
      sentence = sentence.substring(0, sentence.length - 1);
    }

    // tìm từ đầu tiên để tô đỏ
    final match = RegExp(RegExp.escape(targetWord)).firstMatch(sentence);

    if (match == null) {
      // không tìm thấy từ cần tô, hiển thị nguyên văn + dấu
      return Text(rawSentence);
    }

    final int start = match.start;
    final int end = match.end;

    final String before = sentence.substring(0, start);
    final String word = sentence.substring(start, end);
    final String after = sentence.substring(end);



    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28), // bo góc lớn hơn
      ),
      shadowColor: Colors.black54, // bóng đổ mượt hơn
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,

        child: Column(
          children: [
            Container(

              margin: EdgeInsets.symmetric(vertical: 50, horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black26, width: 1),
                borderRadius: BorderRadius.circular(24),
              ),

              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  width: 400,
                  widget.word["image"],
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
              alignment: Alignment.center,
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 30,
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                  children: [
                    TextSpan(text: before),
                    TextSpan(
                      text: word,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    TextSpan(text: after + punctuation),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );

  }

// mặt sau
  Widget _buildBack() {
    return Transform(
      transform: Matrix4.rotationY(pi),
      alignment: Alignment.center,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        shadowColor: Colors.black54,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.6,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          // cũng bỏ color trắng nếu có
          // color: Colors.white,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  textAlign: TextAlign.center,
                  widget.word['word'].toString().toUpperCase() + " (${widget.word['wordType']})",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 35,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  textAlign: TextAlign.center,
                  '${widget.word['phonetic']}  Level: ${widget.word['level']}',
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Colors.grey,
                    fontSize: 30,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  textAlign: TextAlign.center,
                  widget.word['meaning'].toString().toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontSize: 32,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}