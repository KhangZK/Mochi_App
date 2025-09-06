import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mochi_vocab_fake_demo/entities/vocabulary.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Vocabulary> _vocabularies = [];
  Vocabulary? _selectedVocab;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadVocabularies();
  }

  Future<void> _loadVocabularies() async {
    try {
      final String reponse = await rootBundle.loadString(
        "assets/data/vocabulary.json",
      );
      final List<dynamic> data = jsonDecode(reponse);
      List<Vocabulary> vocabularies = [];
      for (var topic in data) {
        for (var word in topic['words']) {
          vocabularies.add(Vocabulary.fromJson(word));
        }
      }

      // // --- In danh sách vocabularies ra console ---
      // print("--- Loaded Vocabularies (${vocabularies.length} items) ---");
      // for (var vocab in vocabularies) {
      //   // Bạn có thể tùy chỉnh cách bạn muốn in mỗi Vocabulary object
      //   // Ví dụ: chỉ in từ và nghĩa
      //   print("Word: ${vocab.word}, Meaning: ${vocab.meaning}");
      //   // Hoặc in toàn bộ object (sẽ hơi khó đọc nếu object phức tạp)
      //   // print(vocab.toJson()); // Nếu bạn có hàm toJson() trong class Vocabulary
      //   // Hoặc từng thuộc tính:
      //   // print("  Word: ${vocab.word}");
      //   // print("  Meaning: ${vocab.meaning}");
      //   // print("  Phonetic: ${vocab.phonetic}");
      //   // print("  Example: ${vocab.example}");
      //   // print("  Image: ${vocab.image}");
      //   // print("  Sound: ${vocab.sound}");
      //   // print("  Level: ${vocab.level}");
      //   // print("  WordType: ${vocab.wordType}");
      //   // print("  Quiz: ${vocab.quiz}"); // Cẩn thận nếu quiz là object phức tạp
      //   // print("--------------------");
      // }
      // print("--- End of Loaded Vocabularies ---");
      // // --- Kết thúc phần in ra console ---

      setState(() {
        _vocabularies = vocabularies;
        _isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _searchWord(String query) {
    try{
      if (query.isEmpty) {
        setState(() {
          _selectedVocab = null;
        });
        return;
      }
      final result = _vocabularies.firstWhere(
            (vocab) => vocab.word.toLowerCase() == query.toLowerCase().trim(),
        orElse:
            () => Vocabulary(
          word: '',
          meaning: '',
          phonetic: '',
          example: '',
          image: '',
          sound: null,
          level: '',
          wordType: '',
          quiz: null,
        ),
      );
      setState(() {
        _selectedVocab = result.word.isEmpty ? null : result;
      });
    }
    catch (e){
      print("Lỗi: $e");
    }
  }

  Future<void> _playSound(String? soundPath) async {
    if (soundPath == null || soundPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("no_sound_available_for_this_word".tr())),
      );
      return;
    }
    try {
      await _audioPlayer.play(
        AssetSource(soundPath.replaceFirst('assets/', '')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("error_playing_sound".tr() + ":" + "$e")));
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("search_title_screen".tr()),
        backgroundColor: Colors.green[600],
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _hasError
                ? Center(
                  child: Text(
                    "error_loading_vocabulary_data".tr(),
                    style: TextStyle(color: Colors.red),
                  ),
                )
                : _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return Column(children: [_buildSearchTextField(), _buildSearchItem()]);
  }

  Widget _buildSearchTextField() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          labelText: "search_placeholder".tr(),
          labelStyle: TextStyle(backgroundColor: Colors.transparent),
          border: OutlineInputBorder(),
          suffixIcon: IconButton(
            onPressed: () => _searchWord(_searchController.text),
            icon: Icon(Icons.search),
          ),
        ),
        onSubmitted: _searchWord,
      ),
    );
  }

  Widget _buildSearchItem() {
    return _searchController.text.isEmpty
        ? Text(
          "search_for_a_word".tr(),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        )
        : (_searchController.text.isNotEmpty && _selectedVocab == null)
        ? Text(
          "word_not_found".tr(),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
        : Expanded(
          child: SingleChildScrollView(
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedVocab!.word,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // IconButton(
                        //   icon: const Icon(Icons.volume_up),
                        //   onPressed: () => _playSound(_selectedVocab!.sound),
                        // ),
                        Container(
                          // margin: EdgeInsets.only(top: 30),
                          child:  ElevatedButton(
                            onPressed: () => _playSound(_selectedVocab!.sound),
                            style: ElevatedButton.styleFrom(
                              shape: CircleBorder(),    // tạo nút hình tròn
                              padding: EdgeInsets.all(8), // kích thước nút (đường kính = padding * 2)
                              backgroundColor: Colors.blue,      // màu nền nút
                            ),
                            child: Icon(Icons.volume_up, size: 24, color: Colors.white), // icon hoặc text
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "phonetic".tr()+": " + _selectedVocab!.phonetic,
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "meaning".tr()+": " + _selectedVocab!.meaning,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "example".tr()+": " + _selectedVocab!.example,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "level".tr()+": " + _selectedVocab!.level,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "type".tr()+": " + _selectedVocab!.wordType,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    Image.asset(
                      _selectedVocab!.image,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (context, error, stackTrace) =>
                              const Text('Image not found'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}
