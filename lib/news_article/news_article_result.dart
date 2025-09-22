import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
// import 'dart:convert';
import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:video_player/video_player.dart';
// import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';

// import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:t_to_v/global.dart' as globals;

import 'package:cloud_firestore/cloud_firestore.dart';
// Green squiggly colors
const Color kResultBg1 = Color(0xFFDDF7DF);
const Color kResultBg2 = Color(0xFF1BB091);
const Color kAppBar = Color(0xFF3F414E);
const Color kText = Color(0xFF3F414E);

class NewsArticleResultPage extends StatefulWidget {
  final String url;
  final String language;

  const NewsArticleResultPage({Key? key, required this.url, required this.language}) : super(key: key);

  @override
  State<NewsArticleResultPage> createState() => _NewsArticleResultPageState();
}

class _NewsArticleResultPageState extends State<NewsArticleResultPage> {
  late VideoPlayerController _controller;
  bool _isFav = false;
  bool _loading = true;
  String? _videoUrl;
  String? _summary;
  String? _responseLanguage;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generateVideoFromArticle();
  }
Future<void> _downloadLink(String url, String filename) async {
  try {
    // Request permission (handle all versions)
    final status = await Permission.manageExternalStorage.request();
    final storageStatus = await Permission.storage.request();

    if (!status.isGranted && !storageStatus.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permission denied. Cannot download file.")),
      );
      return;
    }

    // Get user-visible Downloads folder
    final downloadsDir = Directory('/storage/emulated/0/Download');
    final savePath = '${downloadsDir.path}/mpmp_$filename';

    final dio = Dio();
    await dio.download(url, savePath);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("File downloaded to Downloads folder.")),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Download failed: $e")),
    );
  }
}
Future<void> deductCredit(String userEmail) async {
  final docRef = FirebaseFirestore.instance.collection("users").doc(userEmail);

  await FirebaseFirestore.instance.runTransaction((transaction) async {
    // Get the latest snapshot
    final snapshot = await transaction.get(docRef);

    if (!snapshot.exists) {
      throw Exception("User document does not exist!");
    }

    final currentCredits = snapshot['credits'] ?? 0;

    if (currentCredits > 0) {
      // Deduct 1 credit
      transaction.update(docRef, {'credits': currentCredits - 1});
      print("✅ Credit deducted. New credits: ${currentCredits - 1}");
    } else {
      print("⚠️ No credits left to deduct!");
    }
  });
}
  Future<void> _generateVideoFromArticle() async {
    final uri = Uri.parse('https://jaano-new-hph9enbjbrdjegfb.centralindia-01.azurewebsites.net/generate_video_cloud');

    try {
      var request = http.MultipartRequest('POST', uri);
      request.fields['article'] = widget.url;
      request.fields['language'] = widget.language;
      request.fields['title'] = 'article video';

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        // await deductCredit(globals.userEmail!);

        setState(() {
          _videoUrl = jsonResponse['video_url'];
          _summary = jsonResponse['summary'];
          _responseLanguage = jsonResponse['language'];
        });

        debugPrint("Video URL: $_videoUrl");
        debugPrint("Summary: $_summary");
        debugPrint("Language: $_responseLanguage");

        _controller = VideoPlayerController.network(_videoUrl!)
          ..initialize().then((_) {
            setState(() {
              _loading = false;
            });
          });
      } else {
        setState(() {
          _error = 'Server error: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to connect: $e';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    if (_videoUrl != null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _toggleFavourite() {
    setState(() => _isFav = !_isFav);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kResultBg1,
      appBar: AppBar(
        title: const Text("Result"),
        backgroundColor: kAppBar,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: NewsArticleSquigglyBgPainter())),
          Scrollbar(
            thumbVisibility: true,
            radius: const Radius.circular(8),
            thickness: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Center(
                child: Container(
                  width: 410,
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_loading)
                        const CircularProgressIndicator()
                      else if (_error != null)
                        Text(_error!, style: const TextStyle(color: Colors.red))
                      else ...[
                          if (_videoUrl != null)
                            Stack(
                              children: [
                                AspectRatio(
                                  aspectRatio: _controller.value.aspectRatio,
                                  child: VideoPlayer(_controller),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.download_rounded, color: kAppBar, size: 28),
                                        onPressed: _videoUrl != null
    ? () {
        final nameBase = (_summary != null && _summary!.trim().isNotEmpty)
            ? _summary!.trim().split(" ").first
            : "article";
        final safeName = nameBase.replaceAll(RegExp(r'[^\w\d_-]'), '');
        _downloadLink(_videoUrl!, "$safeName.mp4");
      }
    : null,
 tooltip: "Download",
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        icon: Icon(
                                          _isFav ? Icons.favorite : Icons.favorite_border,
                                          color: _isFav ? Colors.red : kAppBar,
                                          size: 28,
                                        ),
                                        onPressed: _toggleFavourite,
                                        tooltip: _isFav ? "Unfavourite" : "Favourite",
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 20),
                          if (_videoUrl != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: kAppBar,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _controller.value.isPlaying
                                          ? _controller.pause()
                                          : _controller.play();
                                    });
                                  },
                                ),
                                Text(
                                  '${_controller.value.position.inSeconds.toString().padLeft(2, '0')}/${_controller.value.duration.inSeconds.toString().padLeft(2, '0')} sec',
                                  style: const TextStyle(color: kText, fontSize: 12),
                                ),
                              ],
                            ),
                          const SizedBox(height: 20),
                          const SizedBox(height: 18),
                          const Text(
                            "Target Language:",
                            style: TextStyle(
                              color: kText,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            widget.language[0].toUpperCase() + widget.language.substring(1),
                            style: const TextStyle(color: kText, fontSize: 15),
                          ),
                          const SizedBox(height: 24),
                          if (_summary != null) ...[
                            const Text(
                              "Summary:",
                              style: TextStyle(
                                color: kText,
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _summary!,
                              style: TextStyle(color: Colors.grey[800], fontSize: 14),
                              textAlign: TextAlign.justify,
                            ),
                          ],
                        ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class NewsArticleSquigglyBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [Color(0xFFDDF7DF), Color(0xFF1BB091)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final paint1 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.22, size.height * 0.1),
        radius: size.width * 0.28,
      ));
    final squiggle1 = Path()
      ..addOval(Rect.fromCircle(center: Offset(size.width * 0.18, size.height * 0.13), radius: size.width * 0.19));
    canvas.drawPath(squiggle1, paint1);

    final paint2 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.83, size.height * 0.08),
        radius: size.width * 0.21,
      ));
    final squiggle2 = Path();
    squiggle2.moveTo(size.width * 0.67, size.height * 0.06);
    squiggle2.cubicTo(size.width * 0.9, size.height * 0.00, size.width * 0.99, size.height * 0.19, size.width * 0.85, size.height * 0.21);
    squiggle2.arcToPoint(
      Offset(size.width * 0.67, size.height * 0.06),
      radius: Radius.elliptical(size.width * 0.18, size.height * 0.13),
      clockwise: false,
    );
    squiggle2.close();
    canvas.drawPath(squiggle2, paint2);

    final paint3 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.18, size.height * 0.82),
        radius: size.width * 0.33,
      ));
    final squiggle3 = Path();
    squiggle3.moveTo(size.width * -0.05, size.height * 0.86);
    squiggle3.cubicTo(size.width * 0.20, size.height * 0.70, size.width * 0.44, size.height, size.width * 0.18, size.height * 1.05);
    squiggle3.arcToPoint(Offset(size.width * -0.05, size.height * 0.86), radius: Radius.elliptical(size.width * 0.38, size.height * 0.47), largeArc: true, clockwise: false);
    squiggle3.close();
    canvas.drawPath(squiggle3, paint3);

    final paint4 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.82, size.height * 0.97),
        radius: size.width * 0.13,
      ));
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.97), size.width * 0.13, paint4);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
