import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

const Color kAccent = Color(0xFF3F414E);
const Color kText = Color(0xFF3F414E);

class OcrResultPage extends StatefulWidget {
  final File imageFile;

  const OcrResultPage({Key? key, required this.imageFile}) : super(key: key);

  @override
  State<OcrResultPage> createState() => _OcrResultPageState();
}

class _OcrResultPageState extends State<OcrResultPage> with SingleTickerProviderStateMixin {
  String? ocrResult;
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _performOcr(widget.imageFile);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Runs ML Kit OCR and preserves line breaks and block (paragraph) separation.
  Future<void> _performOcr(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
    await textRecognizer.close();

    // Reconstruct text line by line, preserving original formatting
    List<String> lines = [];
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        lines.add(line.text);
      }
      lines.add(""); // Paragraph separation between blocks
    }
    if (lines.isNotEmpty) lines.removeLast();

    setState(() {
      ocrResult = lines.join('\n');
      isLoading = false;
    });
  }

  void _downloadAsPdf() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Download as PDF tapped (implement logic)")),
    );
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
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _downloadAsPdf,
                            icon: const Icon(Icons.download, color: Colors.white),
                            label: const Text(
                              "Download as PDF",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kAccent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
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
