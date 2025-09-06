import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class ResultBottomSheet extends StatefulWidget {
  final bool isCorrect;
  final Map<String, dynamic> data;

  const ResultBottomSheet({
    Key? key,
    required this.isCorrect,
    required this.data,
  }) : super(key: key);

  @override
  State<ResultBottomSheet> createState() => _ResultBottomSheetState();
}

class _ResultBottomSheetState extends State<ResultBottomSheet> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
  }

  void _playSound() async {
    await _audioPlayer.setVolume(0.8);
    await _audioPlayer.play(
      AssetSource(widget.data['sound'].replaceFirst('assets/', '')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height * 0.5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // nút phát âm
            Center(
              child: ElevatedButton(
                onPressed: _playSound,
                style: ElevatedButton.styleFrom(
                  shape: CircleBorder(),
                  padding: EdgeInsets.all(20),
                  backgroundColor: Colors.white,
                ),
                child: Icon(
                  Icons.volume_up,
                  size: 30,
                  color: widget.isCorrect ? Colors.green : Colors.red,
                ),
              ),
            ),

            SizedBox(height: 20),

            Text(
              '${data['word'].toString().toUpperCase()} (${data['wordType']})',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 24,
              ),
            ),
            SizedBox(height: 10),

            Text(
              '${data['meaning']}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
              ),
            ),

            SizedBox(height: 10),

            Text(
              '${data['phonetic']} - Level: ${data['level']}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
              ),
            ),

            SizedBox(height: 10),

            Text(
              'Example: ${data['example']}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
              ),
            ),

            Center(
              child: Container(
                width: 300,
                height: 60,
                margin: EdgeInsets.only(top: 50),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context, widget.isCorrect); // đóng BottomSheet
                    Navigator.pop(context, widget.isCorrect); // thoát về màn trước
                  },
                  child: Text(
                    "next_button".tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: widget.isCorrect ? Colors.green : Colors.red,
                      fontSize: 25,
                    ),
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