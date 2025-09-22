import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
// import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:t_to_v/global.dart' as globals;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
const Color kDialogBg = Color(0xFFF2EDE4);
const Color kAccent = Color(0xFF3F414E);
const Color kText = Color(0xFF3F414E);

class ResultPage extends StatefulWidget {
  final String url;
  const ResultPage({Key? key, required this.url}) : super(key: key);

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  bool _isLoading = true;
  bool _isError = false;
  String? _error;
  String? videoUrl;
  String? audioUrl;
  VideoPlayerController? _controller;
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _fetchMedia();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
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
  Future<void> _fetchMedia() async {
    setState(() {
      _isLoading = true;
      _isError = false;
      _error = null;
    });

    try {
      final uri = Uri.parse('https://jaano-new-hph9enbjbrdjegfb.centralindia-01.azurewebsites.net/socialdownload');
      var req = http.MultipartRequest('POST', uri);
      req.fields['url'] = widget.url;

      var streamedResponse = await req.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        videoUrl = data['video_url']?.toString();
        audioUrl = data['audio_url']?.toString();
        // await deductCredit(globals.userEmail!);

        if (videoUrl != null && videoUrl!.isNotEmpty) {
          _controller = VideoPlayerController.network(videoUrl!)
            ..initialize().then((_) {
              setState(() {}); // To trigger rebuild for AspectRatio
              _controller?.play();
            });
        }

        setState(() {
          _isLoading = false;
          _isError = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _isError = true;
          _error = 'Server error: ${response.statusCode}\n${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isError = true;
        _error = 'Failed: $e';
      });
    }
  }

  void _toggleFavourite() {
    setState(() => _isFav = !_isFav);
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Result"),
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: kDialogBg,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: ResultSquigglyBgPainter())),
          Center(
            child: Scrollbar(
              thumbVisibility: true,
              thickness: 6,
              radius: const Radius.circular(10),
              child: SingleChildScrollView(
                child: Container(
                  width: 410,
                  padding: const EdgeInsets.all(24.0),
                  margin: const EdgeInsets.symmetric(vertical: 30.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _isLoading
                      ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                      : _isError
                      ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48.0),
                    child: Text(
                      _error ?? "Unknown Error!",
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  )
                      : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- Video preview area ---
                      if (_controller != null && _controller!.value.isInitialized)
                        Stack(
                          children: [
                            AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: VideoPlayer(_controller!),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: IconButton(
                                icon: Icon(
                                  _isFav ? Icons.favorite : Icons.favorite_border,
                                  color: _isFav ? Colors.red : kAccent,
                                  size: 28,
                                ),
                                onPressed: _toggleFavourite,
                                tooltip: _isFav ? "Unfavourite" : "Favourite",
                              ),
                            ),
                          ],
                        )
                      else
                        Container(
                          color: Colors.grey[200],
                          height: 180,
                          child: const Center(child: Text("No video preview available.")),
                        ),
                      const SizedBox(height: 16),
                      if (_controller != null && _controller!.value.isInitialized)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: Icon(
                                _controller!.value.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: kAccent,
                              ),
                              onPressed: () {
                                setState(() {
                                  _controller!.value.isPlaying
                                      ? _controller!.pause()
                                      : _controller!.play();
                                });
                              },
                            ),
                            Text(
                              '${(_controller!.value.position.inSeconds).toString().padLeft(2, '0')}/${(_controller!.value.duration.inSeconds).toString().padLeft(2, '0')} sec',
                              style: TextStyle(color: kText, fontSize: 12),
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      // --- Download Buttons, stacked vertically ---
                      ElevatedButton.icon(
                        icon: Icon(Icons.download, color: Colors.white),
                        label: Text("Download Video"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccent,
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          minimumSize: Size(double.infinity, 46),
                        ),
                    onPressed: videoUrl != null
    ? () {
        final uri = Uri.parse(videoUrl!);
        final pathSegments = uri.pathSegments;
        final rawName = pathSegments.isNotEmpty ? pathSegments.last.split('.').first : "video";
        final safeName = rawName.replaceAll(RegExp(r'[^\w\d_-]'), '');
        _downloadLink(videoUrl!, "$safeName.mp4");
      }
    : null,

                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: Icon(Icons.audiotrack, color: Colors.white),
                        label: Text("Download Audio"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccent,
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          minimumSize: Size(double.infinity, 46),
                        ),
                       onPressed: audioUrl != null
    ? () {
        final uri = Uri.parse(audioUrl!);
        final pathSegments = uri.pathSegments;
        final rawName = pathSegments.isNotEmpty ? pathSegments.last.split('.').first : "audio";
        final safeName = rawName.replaceAll(RegExp(r'[^\w\d_-]'), '');
        _downloadLink(audioUrl!, "$safeName.mp3");
      }
    : null,

                      ),
                      const SizedBox(height: 32),

                      // --- No content below this point ---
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

class ResultSquigglyBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFFC29F), Color(0xFFFEF8E3)],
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
        center: Offset(size.width * 0.83, size.height * 0.08), radius: size.width * 0.21,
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
