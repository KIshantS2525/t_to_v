import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';

// Colors remain the same as before
const Color kDialogBg = Color(0xFFF2EDE4);
const Color kText = Color(0xFF3F414E);
const Color kAccent = Color(0xFF3F414E);
const Color kPurple1 = Color(0xFFAAB7E4);
const Color kPurple2 = Color(0xFFD0D5EC);


class DocSummaryResultPage extends StatefulWidget {
  final String fileName;
  final String filePath;
  final String selectedLang;

  const DocSummaryResultPage({
    Key? key,
    required this.fileName,
    required this.filePath,
    required this.selectedLang,
  }) : super(key: key);
  @override
  State<DocSummaryResultPage> createState() => _DocSummaryResultPageState();
}
class _DocSummaryResultPageState extends State<DocSummaryResultPage> {
  String? _summary;
  bool _isLoading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    fetchSummary();
  }
  Future<void> fetchSummary() async {
    final uri = Uri.parse('https://jaano-feevbbf6emhhe7fm.centralindia-01.azurewebsites.net/docsummarize'); // ⬅️ Replace with your actual endpoint
    try {
      var request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath(
          'pdf',                   // ⬅️ form field name must match your backend (from Postman)
          widget.filePath,
        ),
      );
      request.fields['sentences_count'] = '30';  // ⬅️ if your backend also expects this
      request.fields['lang_code'] = 'en';        // ⬅️ optional, only if required
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        setState(() {
          _summary = jsonResponse['summary'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to connect: $e';
        _isLoading = false;
      });
    }
  }

  void _simulateDownload(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Downloading \"${widget.fileName}\"...")),
    );
  }
  void _previewPdf(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: PdfPreviewSheet(filePath: widget.filePath, fileName: widget.fileName),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDialogBg,
      appBar: AppBar(
        title: const Text("Document Summary"),
        backgroundColor: kAccent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: DocSummarySquigglyBgPainter())),
          Padding(
            padding: const EdgeInsets.all(22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with filename
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.fileName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: kText,
                            fontSize: 16,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.download_rounded, color: kText),
                        onPressed: () => _simulateDownload(context),
                        tooltip: "Download PDF",
                      ),
                      IconButton(
                        icon: const Icon(Icons.visibility_rounded, color: kText),
                        onPressed: () => _previewPdf(context),
                        tooltip: "Preview PDF",
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Summary Result Area
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                      ),
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : (_error != null
                          ? Text(
                        _error!,
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      )
                          : Text(
                        _summary ?? "No summary available.",
                        style: const TextStyle(fontSize: 14, color: kText, height: 1.5),
                      )),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class DocSummarySquigglyBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [kPurple1, kPurple2],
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
        center: Offset(size.width * 0.18, size.height * 0.82),
        radius: size.width * 0.33,
      ));
    final squiggle3 = Path();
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
        center: Offset(size.width * 0.82, size.height * 0.97),
        radius: size.width * 0.13,
      ));
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.97), size.width * 0.13, paint4);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// -- PDF Preview Modal Sheet --

class PdfPreviewSheet extends StatefulWidget {
  final String filePath;
  final String fileName;

  const PdfPreviewSheet({Key? key, required this.filePath, required this.fileName}) : super(key: key);

  @override
  State<PdfPreviewSheet> createState() => _PdfPreviewSheetState();
}

class _PdfPreviewSheetState extends State<PdfPreviewSheet> {
  late final PdfController? _pdfController;
  String? _error;

  @override
  void initState() {
    super.initState();
    try {
      // Check that the file exists first!
      final file = File(widget.filePath);
      if (!file.existsSync()) {
        setState(() => _error = "The PDF file does not exist or cannot be accessed.");
        _pdfController = null;
      } else {
        _pdfController = PdfController(document: PdfDocument.openFile(widget.filePath));
      }
    } catch (e) {
      setState(() => _error = 'Unable to open PDF: $e');
      _pdfController = null;
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.fileName),
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _error != null
          ? Center(
        child: Text(
          _error!,
          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      )
          : (_pdfController != null
          ? PdfView(
        controller: _pdfController!,
        // Add navigation or more customization as needed
      )
          : const Center(
        child: CircularProgressIndicator(),
      )),
    );
  }
}
