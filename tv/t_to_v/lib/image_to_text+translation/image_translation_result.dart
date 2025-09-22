import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pic_translator/pic_translator.dart';
import 'package:file_picker/file_picker.dart';

const Color kAccent2 = Color(0xFF3F414E);
const Color kAccent = Color(0xFFFA6E5A);
const Color kText = Color(0xFF3F414E);

class ImageTextTranslationResultPage extends StatefulWidget {
  final File imageFile;
  final String targetLanguage;

  const ImageTextTranslationResultPage({
    Key? key,
    required this.imageFile,
    required this.targetLanguage,
  }) : super(key: key);

  @override
  State<ImageTextTranslationResultPage> createState() =>
      _ImageTextTranslationResultPageState();
}

class _ImageTextTranslationResultPageState
    extends State<ImageTextTranslationResultPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String originalText = "";
  String translatedText = "";
  File? translatedImageFile;
  bool isLoading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _processTranslation();
  }

  Future<void> _processTranslation() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });

    try {
      final result = await PicTranslator.translateImage(
        widget.imageFile.path,
        widget.targetLanguage,
      );
      setState(() {
        originalText = result.originalText?.trim() ?? "";
        translatedText = result.translatedText?.trim() ?? "";
        translatedImageFile = result.translatedImagePath != null
            ? File(result.translatedImagePath!)
            : null;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMsg = "Failed to process image: $e";
      });
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Text copied to clipboard')),
    );
  }

  void _downloadAsPdf(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Download as PDF tapped (implement logic)')),
    );
  }

  Future<void> _downloadTranslatedImage() async {
    if (translatedImageFile == null || !translatedImageFile!.existsSync()) return;

    try {
      // Read bytes from the file
      final bytes = await translatedImageFile!.readAsBytes();

      String? savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save translated image as',
        fileName: translatedImageFile!.path.split(Platform.pathSeparator).last,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        bytes: bytes, // Provide bytes for mobile platforms
      );

      if (savePath != null && savePath.isNotEmpty) {
        // FilePicker already writes the bytes to the user's selected location
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image saved to: $savePath')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save cancelled')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download image: ${e.toString()}')),
      );
    }
  }

  void _showImagePreview(BuildContext context, File img) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black.withOpacity(0.92),
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.file(img),
            ),
            Positioned(
              top: 18,
              left: 16,
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.65),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Positioned(
              top: 18,
              right: 16,
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.65),
                child: IconButton(
                  icon: const Icon(Icons.download, color: Colors.white),
                  onPressed: () async {
                    await _downloadTranslatedImage();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final translationLang =
    widget.targetLanguage.isNotEmpty ? widget.targetLanguage : "Language";
    final String imageName =
        widget.imageFile.path.split(Platform.pathSeparator).last;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E3),
      appBar: AppBar(
        backgroundColor: kAccent2,
        foregroundColor: Colors.white,
        title: const Text("Image to Text + Translation Result"),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: ResultSquigglyBgPainter())),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => _showImagePreview(
                        context, translatedImageFile ?? widget.imageFile
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 3,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                        border: Border.all(color: kAccent.withOpacity(0.08)),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      margin: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        children: [
                          const Icon(Icons.image, color: kAccent2),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              imageName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: kText,
                                fontSize: 15.5,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.zoom_in, color: kAccent, size: 22),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 500,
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
                        ? SizedBox(
                      height: 320,
                      child: Center(
                        child: errorMsg != null
                            ? Text(
                          errorMsg!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 15),
                          textAlign: TextAlign.center,
                        )
                            : const CircularProgressIndicator(
                          color: kAccent,
                        ),
                      ),
                    )
                        : DefaultTabController(
                      length: 2,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TabBar(
                            controller: _tabController,
                            indicatorColor: kAccent,
                            labelColor: kAccent,
                            unselectedLabelColor: kText.withOpacity(0.5),
                            tabs: const [
                              Tab(text: "Original Text"),
                              Tab(text: "Translation"),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 440,
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _ResultTextCard(
                                  text: originalText,
                                  langLabel: "",
                                  copyCallback: () =>
                                      _copyToClipboard(originalText),
                                  downloadCallback: () =>
                                      _downloadAsPdf(originalText),
                                ),
                                // Translation tab with image, zoom, and download
                                translatedImageFile != null
                                    ? Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding:
                                      const EdgeInsets.only(bottom: 10.0),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.language, color: kAccent, size: 20),
                                          const SizedBox(width: 5),
                                          Text(
                                            translationLang,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: kText,
                                            ),
                                          ),
                                          const Spacer(),
                                          IconButton(
                                            tooltip: "Download translated image",
                                            icon: const Icon(Icons.download, color: kAccent, size: 26),
                                            onPressed: _downloadTranslatedImage,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(9),
                                        child: InteractiveViewer(
                                          minScale: 1,
                                          maxScale: 6,
                                          child: Image.file(
                                            translatedImageFile!,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                                    : Center(
                                  child: Text(
                                    "Failed to generate translated image.",
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultTextCard extends StatelessWidget {
  final String text;
  final String langLabel;
  final VoidCallback copyCallback;
  final VoidCallback downloadCallback;

  const _ResultTextCard({
    Key? key,
    required this.text,
    required this.langLabel,
    required this.copyCallback,
    required this.downloadCallback,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFBEFE7),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.only(top: 12, left: 16, right: 16, bottom: 10),
        child: Column(
          children: [
            Row(
              children: [
                Row(
                  children: [
                    const Icon(Icons.language, color: kAccent, size: 20),
                    const SizedBox(width: 5),
                    Text(
                      langLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: kText,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: "Copy to clipboard",
                  icon: const Icon(Icons.copy, color: kAccent),
                  onPressed: copyCallback,
                ),
                IconButton(
                  tooltip: "Download as PDF",
                  icon: const Icon(Icons.download, color: kAccent),
                  onPressed: downloadCallback,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  text.isNotEmpty ? text : "No text detected.",
                  style: const TextStyle(
                      color: kText, fontSize: 16, height: 1.58),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultSquigglyBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFFC96D), kAccent],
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
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width * 0.18, size.height * 0.13),
          radius: size.width * 0.19,
        ),
      );
    canvas.drawPath(squiggle1, paint1);

    // Top right blob
    final paint2 = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.83, size.height * 0.08),
          radius: size.width * 0.21,
        ),
      );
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
      ..shader = gradient.createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.18, size.height * 0.82),
          radius: size.width * 0.33,
        ),
      );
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
      ..shader = gradient.createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.82, size.height * 0.97),
          radius: size.width * 0.13,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.97),
      size.width * 0.13,
      paint4,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
