import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:t_to_v/global.dart' as globals;

import 'package:cloud_firestore/cloud_firestore.dart';

const Color kAccent = Color(0xFF3F414E);
const Color kText = Color(0xFF3F414E);

const Map<String, String> supportedLangs = {
  "english": "en",
  "hindi": "hi",
  "urdu": "ur",
  "gujarati": "gu",
  "marathi": "mr",
  "malayalam": "ml",
  "tamil": "ta",
  "telugu": "te",
  "kannada": "kn",
  "bengali": "bn",
  "assamese": "as",
  "oriya": "or",
  "punjabi": "pa",
  "bhojpuri": "hi",
};

class AudioConversionResultPage extends StatefulWidget {
  final String fileName;
  final String language;
  final String filePath;

  const AudioConversionResultPage({
    Key? key,
    required this.fileName,
    required this.language,
    required this.filePath,
  }) : super(key: key);

  @override
  State<AudioConversionResultPage> createState() => _AudioConversionResultPageState();
}

class _AudioConversionResultPageState extends State<AudioConversionResultPage> {
  bool _isFavorite = false;
  late AudioPlayer _audioPlayer;
  late AudioPlayer _translatedPlayer;
  bool _isAudioReady = false;
  bool _isPlaying = false;

  // For API loading and result
  bool _isLoading = true;
  String? _apiError;
  String? _transcribedText;
  String? _translatedText;
  String? _translatedAudioUrl;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _translatedPlayer = AudioPlayer();
    _setupAndSendAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _translatedPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_audioPlayer.playerState.playing) {
      _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      _audioPlayer.play();
      setState(() => _isPlaying = true);
    }
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
  }
  /// Converts audio to WAV if needed (for now only WAV is accepted, see previous discussion for ffmpeg integration)
  Future<File> _ensureWav(String filePath) async {
      return File(filePath);
  }

  Future<void> _setupAndSendAudio() async {
    setState(() {
      _isLoading = true;
      _apiError = null;
      _transcribedText = null;
      _translatedText = null;
      _translatedAudioUrl = null;
    });

    try {
      final wavFile = await _ensureWav(widget.filePath);
      await _audioPlayer.setFilePath(wavFile.path);

      final uri = Uri.parse("https://jaano-new-hph9enbjbrdjegfb.centralindia-01.azurewebsites.net/audiotoaudio");
      var req = http.MultipartRequest('POST', uri);
      req.files.add(await http.MultipartFile.fromPath('audio', wavFile.path));

      // --- Use the code instead of display name ---
      final langCode =
          supportedLangs[widget.language.trim().toLowerCase()] ?? "en";
      req.fields["lang_code"] = langCode;
      // --------------------------------------------

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _transcribedText = data["Original Text"]?.toString();
          _translatedText = data["Translated Text"]?.toString();
          _translatedAudioUrl = data["translated_audio_url"]?.toString();
          _isAudioReady = true;
          _isLoading = false;
        });
        if (_translatedAudioUrl != null && _translatedAudioUrl!.isNotEmpty) {
          await _translatedPlayer.setUrl(_translatedAudioUrl!);
        }
      } else {
        setState(() {
          _apiError = "Server error: ${res.statusCode}\n${res.body}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _apiError = "Failed: $e";
        _isLoading = false;
      });
    }
  }
  Future<void> _downloadTranslatedAudio() async {
  if (_translatedAudioUrl == null || _translatedAudioUrl!.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("No translated audio to download.")),
    );
    return;
  }

  // Request storage permission
  if (Platform.isAndroid && await Permission.manageExternalStorage.isDenied) {
    final status = await Permission.manageExternalStorage.request();

    if (!status.isGranted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Permission Required"),
          content: const Text(
            "Storage permission is required to save the file. "
            "Please allow access in app settings.",
          ),
          actions: [
            TextButton(
              child: const Text("Open Settings"),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      );
      return;
    }
  }

  try {
    // Downloads folder
    final dir = Directory("/storage/emulated/0/Download");
    if (!dir.existsSync()) dir.createSync(recursive: true);

    // Detect original extension
    String extension = '';
    if (widget.fileName.contains('.')) {
      extension = widget.fileName.split('.').last;
    }

    // Add mpmp_ prefix
    String newFileName = "mpmp_${widget.fileName}";
    if (extension.isEmpty) {
      // default to .mp3 if no extension is found
      newFileName += ".mp3";
    }

    final savePath = "${dir.path}/$newFileName";

    // Download
    await Dio().download(_translatedAudioUrl!, savePath);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Downloaded to $savePath")),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Download failed: $e")),
    );
  }
}

//   Future<void> _downloadTranslatedAudio() async {
//   if (_translatedAudioUrl == null || _translatedAudioUrl!.isEmpty) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("No translated audio to download.")),
//     );
//     return;
//   }

//   // Request storage permission only when needed
//   if (Platform.isAndroid && await Permission.manageExternalStorage.isDenied) {
//     final status = await Permission.manageExternalStorage.request();

//     if (!status.isGranted) {
//       showDialog(
//         context: context,
//         builder: (context) => AlertDialog(
//           title: const Text("Permission Required"),
//           content: const Text(
//             "Storage permission is required to save the file. "
//             "Please allow access in app settings.",
//           ),
//           actions: [
//             TextButton(
//               child: const Text("Open Settings"),
//               onPressed: () {
//                 openAppSettings();
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         ),
//       );
//       return;
//     }
//   }

//   try {
//     // Define save path
//     final dir = Directory("/storage/emulated/0/Download");
//     if (!dir.existsSync()) dir.createSync(recursive: true);
    
//     final fileName = widget.fileName.replaceAll(".wav", "_translated.wav");
//     final savePath = "${dir.path}/$fileName";

//     // Download file
//     await Dio().download(_translatedAudioUrl!, savePath);

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("Downloaded to $savePath")),
//     );
//   } catch (e) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("Download failed: $e")),
//     );
//   }
// }


  String _formatDuration(Duration? d) {
    if (d == null) return "0:00";
    final mm = d.inMinutes.remainder(60).toString();
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$mm:$ss";
  }

  Widget _buildAudioPlayerTile({
    required String label,
    required AudioPlayer player,
    required String fileName,
    Color? tileColor,
  }) {
    return StreamBuilder<PlayerState>(
      stream: player.playerStateStream,
      builder: (context, snapshotState) {
        final isPlaying = snapshotState.data?.playing ?? false;
        return StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (context, snapshotPos) {
            final pos = snapshotPos.data ?? Duration.zero;
            final duration = player.duration ?? Duration.zero;
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              color: tileColor ?? kAccent.withOpacity(0.08),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    ClipOval(
                      child: Material(
                        color: (tileColor ?? kAccent).withOpacity(0.13),
                        child: IconButton(
                          icon: Icon(
                            isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                            color: kAccent,
                            size: 36,
                          ),
                          onPressed: () {
                            if (isPlaying) {
                              player.pause();
                            } else {
                              player.play();
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fileName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: kText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (label.isNotEmpty)
                            Text(
                              label,
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          Row(
                            children: [
                              Text(
                                _formatDuration(pos),
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                              Expanded(
                                child: Slider(
                                  value: pos.inMilliseconds.clamp(0, duration.inMilliseconds).toDouble(),
                                  min: 0,
                                  max: (duration.inMilliseconds > 0)
                                      ? duration.inMilliseconds.toDouble()
                                      : 1,
                                  onChanged: (double value) {
                                    player.seek(Duration(milliseconds: value.floor()));
                                  },
                                  activeColor: kAccent,
                                  inactiveColor: Colors.grey[300],
                                  thumbColor: kAccent,
                                ),
                              ),
                              Text(
                                _formatDuration(duration),
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E3),
      appBar: AppBar(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        title: const Text("Converted Audio"),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: ResultSquigglyBgPainter())),
          Center(
            child: Container(
              padding: const EdgeInsets.all(22),
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12)],
              ),
              child: _isLoading
                  ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
                  : _apiError != null
                  ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  _apiError!,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              )
                  : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildAudioPlayerTile(
                      label: "Original Audio",
                      player: _audioPlayer,
                      fileName: widget.fileName,
                    ),
                    if (_translatedAudioUrl != null)
                      _buildAudioPlayerTile(
                        label: "Translated Audio",
                        player: _translatedPlayer,
                        fileName: _translatedAudioUrl!,
                        tileColor: Colors.green.withOpacity(0.05),
                      ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("transcribed_text:", style: TextStyle(fontWeight: FontWeight.bold)),
                          SelectableText(_transcribedText ?? "-", style: const TextStyle(fontSize: 14)),
                          const SizedBox(height: 12),
                          const Text("translated_text:", style: TextStyle(fontWeight: FontWeight.bold)),
                          SelectableText(_translatedText ?? "-", style: const TextStyle(fontSize: 14)),
                          const SizedBox(height: 12),
                          ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: "Download",
                          onPressed: _downloadTranslatedAudio,
                          icon: const Icon(Icons.download_rounded, color: kAccent, size: 28),
                        ),
                        IconButton(
                          tooltip: _isFavorite ? "Unfavorite" : "Favorite",
                          onPressed: _toggleFavorite,
                          icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _isFavorite ? Colors.red : kAccent,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultSquigglyBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFA9658), Color(0xFFF4E265)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final paint1 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.22, size.height * 0.1),
        radius: size.width * 0.28,
      ));
    Path squiggle1 = Path()
      ..addOval(Rect.fromCircle(center: Offset(size.width * 0.18, size.height * 0.13), radius: size.width * 0.19));
    canvas.drawPath(squiggle1, paint1);

    final paint2 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.83, size.height * 0.08),
        radius: size.width * 0.21,
      ));
    Path squiggle2 = Path();
    squiggle2.moveTo(size.width * 0.67, size.height * 0.06);
    squiggle2.cubicTo(
      size.width * 0.9, size.height * 0.00,
      size.width * 0.99, size.height * 0.19,
      size.width * 0.85, size.height * 0.21,
    );
    squiggle2.arcToPoint(
      Offset(size.width * 0.67, size.height * 0.06),
      radius: Radius.elliptical(size.width * 0.18, size.height * 0.13),
      clockwise: false,
    );
    squiggle2.close();
    canvas.drawPath(squiggle2, paint2);

    final paint3 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.18, size.height * 0.82), radius: size.width * 0.33,
      ));
    Path squiggle3 = Path();
    squiggle3.moveTo(size.width * -0.05, size.height * 0.86);
    squiggle3.cubicTo(
      size.width * 0.20, size.height * 0.70,
      size.width * 0.44, size.height,
      size.width * 0.18, size.height * 1.05,
    );
    squiggle3.arcToPoint(
      Offset(size.width * -0.05, size.height * 0.86),
      radius: Radius.elliptical(size.width * 0.38, size.height * 0.47),
      largeArc: true,
      clockwise: false,
    );
    squiggle3.close();
    canvas.drawPath(squiggle3, paint3);

    final paint4 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.82, size.height * 0.97), radius: size.width * 0.13,
      ));
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.97), size.width * 0.13, paint4);
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
