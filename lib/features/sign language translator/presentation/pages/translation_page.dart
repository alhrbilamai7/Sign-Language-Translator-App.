import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

import '../../../../Data/Model/translation_enum.dart';
import '../../../../core/utils/SnackBar/snackbar.helper.dart';
import '../widgets/build_language_selector.dart';

class TranslationPage extends StatefulWidget {
  final TranslationEnum fromTranslation;
  final TranslationEnum toTranslation;

  const TranslationPage(
      {super.key, required this.fromTranslation, required this.toTranslation});

  @override
  State<TranslationPage> createState() => _TranslationPageState();
}

class _TranslationPageState extends State<TranslationPage> {
  final baseUrl = 'http://192.168.1.23:8000';
  TextEditingController inputController = TextEditingController();
  String? selectedImagePath;
  bool isRecording = false;
  String? recordedFilePath;
  final record = AudioRecorder();
  final audioPlayer = AudioPlayer();
  int _countdown = 10;
  bool isPlaying = false;
  VideoPlayerController? _videoController;
  TranslationEnum? fromTranslation;
  TranslationEnum? toTranslation;
  File? _translatedImage;
  String? detectedSign;
  String? audioUrl;
  Duration audioDuration = Duration.zero;
  PlayerState playerState = PlayerState.stopped;

  Future<void> _initRecorder() async {
    await Permission.microphone.request();
  }

  @override
  void initState() {
    super.initState();
    fromTranslation = widget.fromTranslation;
    toTranslation = widget.toTranslation;
    audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() {
        playerState = state;
        isPlaying = state == PlayerState.playing;
      });
    });
    _initRecorder();
  }

  Future<void> _loadAndPlayVideo(String videoUrl) async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    await controller.initialize();
    setState(() {
      _videoController = controller;
    });
    controller.play();
  }

  Future<void> _handleJsonVideoResponse(http.Response response) async {
    final json = jsonDecode(response.body);
    if (response.statusCode == 200 && json["video_url"] != null) {
      await _loadAndPlayVideo(json["video_url"]);
    } else {
      SnackbarHelper.showError(context,
          title: json["error"] ?? "خطأ غير متوقع");
    }
  }

  Future<void> _getVideoUrlAndPlay(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/match_text_url'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text}),
      );
      await _handleJsonVideoResponse(response);
    } catch (e) {
      print("💥 Exception: $e");
    }
  }

  Future<void> _sendRecordedAudioToApi(String path) async {
    try {
      final request =
      http.MultipartRequest('POST', Uri.parse('$baseUrl/process_audio'));
      request.files.add(await http.MultipartFile.fromPath('file', path));
      final response = await request.send();
      final res = await http.Response.fromStream(response);
      await _handleJsonVideoResponse(res);
    } catch (e) {
      print("💥 Exception: $e");
    }
  }

  Future<void> _handleTextTranslation() async {
    if (inputController.text.isEmpty) {
      SnackbarHelper.showError(context, title: "عليك كتابة نص اولا");
      return;
    }
    await _getVideoUrlAndPlay(inputController.text);
  }

  Future<void> _handleVoiceTranslation() async {
    await _sendRecordedAudioToApi(recordedFilePath!);
  }

  Future<void> _handleVideoText(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/process_text'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text}),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final audioUrl = json['audio_url'];

        if (toTranslation == TranslationEnum.voice) {
          await _playSignAudio(audioUrl);
        } else if (toTranslation == TranslationEnum.text) {
          setState(() {
            detectedSign = json['recognized_text'];
          });
        }
      } else {
        final json = jsonDecode(response.body);
        SnackbarHelper.showError(context,
            title: json["error"] ?? "فشل في معالجة النص");
      }
    } catch (e) {
      print("🔥 Error in _handleVideoText: $e");
      SnackbarHelper.showError(context, title: "خطأ غير متوقع");
    }
  }

  Future<void> _handleSignTranslation() async {
    if (selectedImagePath == null) {
      SnackbarHelper.showError(context, title: "عليك اختيار صورة أولا");
      return;
    }

    final file = File(selectedImagePath!);
    final ext = file.path.split('.').last.toLowerCase();

    if (ext == 'mp4' || ext == 'mov') {
      final filename = file.uri.pathSegments.last;
      final nameWithoutExtension = filename.split('.').first;
      await _handleVideoText(nameWithoutExtension);
      return;
    }

    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/detect'));
    request.files
        .add(await http.MultipartFile.fromPath('file', selectedImagePath!));
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      if (toTranslation == TranslationEnum.text) {
        setState(() {
          detectedSign = json['detected_sign'];
        });
      } else if (toTranslation == TranslationEnum.voice) {
        await _playSignAudio(json['audio_url']);
      }
    } else {
      final json = jsonDecode(response.body);
      SnackbarHelper.showError(context, title: json["error"] ?? "فشل المعالجة");
    }
  }

  Future<void> _playSignAudio(String? url) async {
    try {
      if (url == null) {
        SnackbarHelper.showError(context, title: "فشل في جلب رابط الصوت");
        return;
      }

      audioUrl = url;
      await audioPlayer.play(UrlSource(audioUrl!));
      setState(() => isPlaying = true);

      audioPlayer.onPlayerComplete.listen((_) {
        setState(() => isPlaying = false);
      });
    } catch (e) {
      print("Error playing audio: $e");
      SnackbarHelper.showError(context, title: "فشل تشغيل الصوت");
    }
  }

  void _sendToApi() async {
    try {
      if (fromTranslation == TranslationEnum.text) {
        await _handleTextTranslation();
      } else if (fromTranslation == TranslationEnum.voice &&
          recordedFilePath != null) {
        await _handleVoiceTranslation();
      } else if (fromTranslation == TranslationEnum.sign) {
        await _handleSignTranslation();
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  void _startRecording() async {
    final dir = await getTemporaryDirectory();
    recordedFilePath = '${dir.path}/record.wav';

    await record.start(
      RecordConfig(
        numChannels: 1,
        encoder: AudioEncoder.wav,
        bitRate: 25600,
        sampleRate: 16000,
        noiseSuppress: true,
      ),
      path: recordedFilePath!,
    );

    setState(() {
      isRecording = true;
      _countdown = 10;
    });

    for (int i = _countdown; i > 0; i--) {
      await Future.delayed(Duration(seconds: 1));
      if (!mounted || !isRecording) return;
      setState(() {
        _countdown = i - 1;
      });
    }
    _stopRecording();
    print("🎙️ Recording started: $recordedFilePath");
  }

  Future<void> _stopRecording() async {
    if (await record.isRecording()) {
      final path = await record.stop();
      if (mounted) {
        setState(() {
          isRecording = false;
          recordedFilePath = path;
        });
      }
      print("🛑 Recording stopped.");
    }
  }

  Future<void> _playRecording() async {
    if (recordedFilePath != null && await File(recordedFilePath!).exists()) {
      await audioPlayer.play(DeviceFileSource(recordedFilePath!));
    } else {
      print("❌ No recording found");
    }
  }

  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                leading: Icon(Icons.image),
                title: Text("اختيار صورة"),
                onTap: () async {
                  final pickedFile = await ImagePicker().pickMedia();
                  if (pickedFile != null) {
                    final path = pickedFile.path;
                    final isVideo = path.toLowerCase().endsWith(".mp4") ||
                        path.toLowerCase().endsWith(".mov");

                    setState(() {
                      selectedImagePath = path;
                      _videoController = null;
                      if (isVideo) {
                        _loadAndPlayVideo(path);
                      }
                      _translatedImage = isVideo ? null : File(path);
                    });

                    Navigator.of(context).pop();
                  }
                }),
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("التقاط صورة"),
              onTap: () async {
                final pickedFile =
                await ImagePicker().pickImage(source: ImageSource.camera);
                if (pickedFile != null) {
                  setState(() {
                    selectedImagePath = pickedFile.path;
                    _translatedImage = File(pickedFile.path);
                    _videoController = null;
                  });
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text("مترجم لغة الإشارة")),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              LanguageSelector(
                toTranslation: toTranslation!,
                fromTranslation: fromTranslation!,
              ),
              _buildInputView(),
              SizedBox(height: 16),
              _buildOutputPreview(),
              if (audioUrl != null && audioDuration.inMilliseconds > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                      iconSize: 40,
                      onPressed: () async {
                        if (isPlaying) {
                          await audioPlayer.pause();
                        } else {
                          if (playerState == PlayerState.completed) {
                            await audioPlayer.seek(Duration.zero);
                          }
                          await audioPlayer.resume();
                        }
                      },
                    ),
                  ],
                ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _sendToApi,
          child: Icon(Icons.send),
        ),
      ),
    );
  }

  Widget _buildInputView() {
    switch (fromTranslation) {
      case TranslationEnum.text:
        return _buildTextInput();
      case TranslationEnum.voice:
        return _buildVoiceInput();
      case TranslationEnum.sign:
        return _buildSignInput();
      case null:
        throw UnimplementedError();
    }
  }

  Widget _buildTextInput() {
    return TextField(
      controller: inputController,
      decoration: InputDecoration(labelText: "أدخل النص هنا"),
    );
  }

  Widget _buildVoiceInput() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!isRecording)
            IconButton(
              icon: Icon(Icons.mic),
              onPressed: _startRecording,
            ),
          if (isRecording)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "⏱️ $_countdown ثانية",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          if (recordedFilePath != null && _countdown == 0)
            IconButton(
              icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
              onPressed: _playRecording,
            ),
        ],
      ),
    );
  }

  Widget _buildSignInput() {
    return Center(
      child: ElevatedButton(
        onPressed: _showBottomSheet,
        child: Text("إرفاق صورة / فيديو"),
      ),
    );
  }

  Widget _buildOutputPreview() {
    if (detectedSign != null) {
      return Text(
        "الإشارة المكتشفة: $detectedSign",
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      );
    } else if (_translatedImage != null) {
      return Image.file(_translatedImage!); // صورة فقط
    } else if (_videoController != null &&
        _videoController!.value.isInitialized) {
      return AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: VideoPlayer(_videoController!),
      );
    } else {
      return Text("لا يوجد نتيجة بعد");
    }
  }

  @override
  void dispose() {
    inputController.dispose();
    record.dispose();
    audioPlayer.dispose();
    _videoController?.dispose();
    super.dispose();
  }
}
