// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// // import 'package:pdf/widgets.dart' as pw;
// // import 'package:pdf/pdf.dart';
// // import 'package:permission_handler/permission_handler.dart';
// // import 'package:path_provider/path_provider.dart';
// import 'package:file_picker/file_picker.dart';
// import 'dart:convert'; 
// const Color kAccent = Color(0xFF3F414E);
// const Color kText = Color(0xFF3F414E);

// class OcrResultPage extends StatefulWidget {
//   final File imageFile;

//   const OcrResultPage({Key? key, required this.imageFile}) : super(key: key);

//   @override
//   State<OcrResultPage> createState() => _OcrResultPageState();
// }

// class _OcrResultPageState extends State<OcrResultPage> with SingleTickerProviderStateMixin {
//   String? ocrResult;
//   bool isLoading = true;
//   late TabController _tabController;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     _performOcr(widget.imageFile);
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   /// Runs ML Kit OCR and preserves line breaks and block (paragraph) separation.
//   Future<void> _performOcr(File imageFile) async {
//     final inputImage = InputImage.fromFile(imageFile);
//     final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

//     final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
//     await textRecognizer.close();

//     // Reconstruct text line by line, preserving original formatting
//     List<String> lines = [];
//     for (final block in recognizedText.blocks) {
//       for (final line in block.lines) {
//         lines.add(line.text);
//       }
//       lines.add(""); // Paragraph separation between blocks
//     }
//     if (lines.isNotEmpty) lines.removeLast();

//     setState(() {
//       ocrResult = lines.join('\n');
//       isLoading = false;
//     });
//   }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:t_to_v/global.dart' as globals;
import 'package:cloud_firestore/cloud_firestore.dart';
const Color kAccent = Color(0xFF3F414E);
const Color kText = Color(0xFF3F414E);

class OcrResultPage extends StatefulWidget {
  final File imageFile;
  final String selectedLanguage; // Pass selected language from previous screen

  const OcrResultPage({
    Key? key,
    required this.imageFile,
    required this.selectedLanguage,
  }) : super(key: key);

  @override
  State<OcrResultPage> createState() => _OcrResultPageState();
}

class _OcrResultPageState extends State<OcrResultPage>
    with SingleTickerProviderStateMixin {
  String? ocrResult;
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _performOcr(widget.imageFile, widget.selectedLanguage);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
Future<void> _performOcr(File imageFile, String selectedLanguage) async {
  try {
    setState(() => isLoading = true);

    // Prepare multipart request
    var uri = Uri.parse("https://jaano-new-hph9enbjbrdjegfb.centralindia-01.azurewebsites.net/ocr");
    var request = http.MultipartRequest("POST", uri);

    // Add text field for language
    // request.fields['language'] = selectedLanguage;

    // Add image file
    request.files.add(
      await http.MultipartFile.fromPath(
        'file', // <-- This must match the backend's expected field name
        imageFile.path,
      ),
    );

    // Send request
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
  final data = jsonDecode(response.body);

  setState(() {
    // Merge list of strings into a single string
    if (data["detected_text"] is List) {
      ocrResult = (data["detected_text"] as List).join("\n");
    } else {
      ocrResult = data["detected_text"] ?? "";
    }

    print(ocrResult);
    isLoading = false;
  });
}
else {
      throw Exception("Server returned ${response.statusCode}");
    }
  } catch (e) {
    setState(() => isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("OCR failed: $e")),
    );
  }
}

void _downloadAsPdf(String summaryText) async {
  try {
    // Convert the summary to bytes
    final Uint8List fileBytes = Uint8List.fromList(utf8.encode(summaryText));

    // Ask user where to save it
    String? savePath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save summary as',
      fileName: "summary.txt", // You can use widget.fileName here if needed
      type: FileType.custom,
      allowedExtensions: ['txt'],
      bytes: fileBytes, // 🔽 Actual content
    );

    if (savePath != null && savePath.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Summary saved to: $savePath')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Save cancelled')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to save summary: ${e.toString()}')),
    );
  }
}
  void _copyToClipboard() {
    if (ocrResult != null && ocrResult!.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: ocrResult!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Text copied to clipboard")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E3),
      appBar: AppBar(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        title: const Text("OCR Result"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.image), text: "Image"),
            Tab(icon: Icon(Icons.text_snippet), text: "Text"),
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: ResultSquigglyBgPainter())),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Container(
                width: 430,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Display image
                    SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.file(
                            widget.imageFile,
                            width: 350,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                    // Tab 2: Display formatted text
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Extracted Text",
                                style: TextStyle(
                                  color: kAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 19,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: "Copy to clipboard",
                              icon: Icon(Icons.copy, color: kAccent),
                              onPressed: _copyToClipboard,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          constraints: const BoxConstraints(minHeight: 120, maxHeight: 330),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F3EE),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SingleChildScrollView(
                            child: Text(
                              ocrResult?.isNotEmpty == true
                                  ? ocrResult!
                                  : "No text found in the selected image.",
                              style: const TextStyle(
                                color: kText,
                                fontSize: 16,
                                height: 1.6,
                                fontFamily: 'monospace', // Helps preserve indentation
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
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
      colors: [Color(0xFFFFC365), Color(0xFF6CD9FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    // Top left squiggle
    final paint1 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.22, size.height * 0.1),
        radius: size.width * 0.28,
      ));
    Path squiggle1 = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(size.width * 0.18, size.height * 0.13),
        radius: size.width * 0.19,
      ));
    canvas.drawPath(squiggle1, paint1);

    // Top right blob
    final paint2 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.83, size.height * 0.08),
        radius: size.width * 0.21,
      ));
    Path squiggle2 = Path();
    squiggle2.moveTo(size.width * 0.67, size.height * 0.06);
    squiggle2.cubicTo(
      size.width * 0.9,
      size.height * 0.00,
      size.width * 0.99,
      size.height * 0.19,
      size.width * 0.85,
      size.height * 0.21,
    );
    squiggle2.arcToPoint(
      Offset(size.width * 0.67, size.height * 0.06),
      radius: Radius.elliptical(size.width * 0.18, size.height * 0.13),
      clockwise: false,
    );
    squiggle2.close();
    canvas.drawPath(squiggle2, paint2);

    // Lower left blob
    final paint3 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.18, size.height * 0.82),
        radius: size.width * 0.33,
      ));
    Path squiggle3 = Path();
    squiggle3.moveTo(size.width * -0.05, size.height * 0.86);
    squiggle3.cubicTo(
      size.width * 0.20,
      size.height * 0.70,
      size.width * 0.44,
      size.height,
      size.width * 0.18,
      size.height * 1.05,
    );
    squiggle3.arcToPoint(
      Offset(size.width * -0.05, size.height * 0.86),
      radius: Radius.elliptical(size.width * 0.38, size.height * 0.47),
      largeArc: true,
      clockwise: false,
    );
    squiggle3.close();
    canvas.drawPath(squiggle3, paint3);

    // Lower right circle dot
    final paint4 = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(
        center: Offset(size.width * 0.82, size.height * 0.97),
        radius: size.width * 0.13,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.97),
      size.width * 0.13,
      paint4,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
