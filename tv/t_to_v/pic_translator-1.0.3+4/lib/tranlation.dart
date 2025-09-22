import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:translator/translator.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Text Translator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const ImageTranslatorScreen(),
    );
  }
}

class ImageTranslatorScreen extends StatefulWidget {
  const ImageTranslatorScreen({super.key});

  @override
  _ImageTranslatorScreenState createState() => _ImageTranslatorScreenState();
}

class _ImageTranslatorScreenState extends State<ImageTranslatorScreen> {
  final ImagePicker _picker = ImagePicker();
  final textRecognizer = TextRecognizer();
  final translator = GoogleTranslator();

  File? _imageFile;
  String _extractedText = '';
  String _translatedText = '';
  bool _isProcessing = false;
  String _targetLanguage = 'es'; // Default target language (Spanish)

  // List of available languages for translation
  final Map<String, String> _languages = {
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'zh-cn': 'Chinese',
    'ja': 'Japanese',
    'ru': 'Russian',
    'ar': 'Arabic',
    'hi': 'Hindi',
    'hi-en': 'Hinglish',
    'pt': 'Portuguese',
  };

  @override
  void dispose() {
    textRecognizer.close();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.storage,
    ].request();

    if (statuses[Permission.camera] != PermissionStatus.granted ||
        statuses[Permission.storage] != PermissionStatus.granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permissions not granted')),
      );
    }
  }

  Future<void> _getImageFromSource(ImageSource source) async {
    await _requestPermissions();

    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _extractedText = '';
        _translatedText = '';
        _isProcessing = true;
      });

      await _processImage();
    }
  }

  Future<void> _processImage() async {
    if (_imageFile == null) return;

    try {
      // Process image with ML Kit
      final inputImage = InputImage.fromFile(_imageFile!);
      final recognizedText = await textRecognizer.processImage(inputImage);

      setState(() {
        _extractedText = recognizedText.text;
        _isProcessing = false;
      });

      // Translate the extracted text
      await _translateText();
    } catch (e) {
      setState(() {
        _extractedText = 'Error: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _translateText() async {
    if (_extractedText.isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Special handling for Hinglish
      if (_targetLanguage == 'hi-en') {
        await _translateToHinglish();
      } else {
        final translation = await translator.translate(
          _extractedText,
          to: _targetLanguage,
        );

        setState(() {
          _translatedText = translation.text;
          _isProcessing = false;
        });
      }
    } catch (e) {
      setState(() {
        _translatedText = 'Translation error: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _translateToHinglish() async {
    try {
      // First translate to Hindi
      final hindiTranslation = await translator.translate(
        _extractedText,
        to: 'hi',
      );

      // Then blend with English for common terms
      String hinglishText = _convertToHinglish(hindiTranslation.text);

      setState(() {
        _translatedText = hinglishText;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _translatedText = 'Hinglish translation error: $e';
        _isProcessing = false;
      });
    }
  }

  String _convertToHinglish(String hindiText) {
    // This is a simplified approach to creating Hinglish
    // A more sophisticated implementation would use NLP techniques

    // Common English words to keep in English even in Hinglish
    Map<String, String> commonEnglishTerms = {
      'इंटरनेट': 'internet',
      'कंप्यूटर': 'computer',
      'मोबाइल': 'mobile',
      'फोन': 'phone',
      'टेक्नोलॉजी': 'technology',
      'वेबसाइट': 'website',
      'ऑनलाइन': 'online',
      'ऑफलाइन': 'offline',
      'फोटो': 'photo',
      'वीडियो': 'video',
      'डाउनलोड': 'download',
      'अपलोड': 'upload',
      'सॉफ्टवेयर': 'software',
      'हार्डवेयर': 'hardware',
    };

    String hinglishText = hindiText;
    commonEnglishTerms.forEach((hindi, english) {
      hinglishText = hinglishText.replaceAll(hindi, english);
    });

    return hinglishText;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Text Translator'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _targetLanguage = value;
                if (_extractedText.isNotEmpty) {
                  _translateText();
                }
              });
            },
            itemBuilder: (context) {
              return _languages.entries.map((entry) {
                return PopupMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Text(_languages[_targetLanguage] ?? 'Language'),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            if (_imageFile != null)
              Container(
                margin: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Image.file(
                  _imageFile!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              )
            else
              Container(
                margin: const EdgeInsets.all(16.0),
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: const Center(
                  child: Text('No image selected'),
                ),
              ),
            const SizedBox(height: 20),
            if (_isProcessing)
              const CircularProgressIndicator()
            else
              Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Extracted Text:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(_extractedText.isEmpty
                          ? 'No text detected'
                          : _extractedText),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Translated Text:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(_translatedText.isEmpty
                          ? 'No translation available'
                          : _translatedText),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () => _getImageFromSource(ImageSource.camera),
            heroTag: 'camera',
            tooltip: 'Take a Photo',
            child: const Icon(Icons.camera_alt),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: () => _getImageFromSource(ImageSource.gallery),
            heroTag: 'gallery',
            tooltip: 'Pick from Gallery',
            child: const Icon(Icons.photo_library),
          ),
        ],
      ),
    );
  }
}

//////////////////
//import 'dart:io';
// import 'dart:ui' as ui;
// import 'dart:async';
// import 'dart:typed_data';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:google_ml_kit/google_ml_kit.dart';
// import 'package:translator/translator.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:image/image.dart' as img;
// import 'package:google_fonts/google_fonts.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   // Initialize fonts - you'll need to add appropriate font loading logic here
//   await loadFonts();
//   runApp(const MyApp());
// }
//
// Future<void> loadFonts() async {
//   // This ensures fonts are properly loaded
//   // You can use Google Fonts package for runtime font loading
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Image Text Translator',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//         fontFamily: 'Roboto', // Use a default font family that supports many scripts
//       ),
//       supportedLocales: const [
//         Locale('en'), // English
//         Locale('es'), // Spanish
//         Locale('hi'), // Hindi
//         Locale('fr'), // French
//         Locale('de'), // German
//         Locale('zh'), // Chinese
//         Locale('ja'), // Japanese
//         Locale('ru'), // Russian
//         Locale('ar'), // Arabic
//         Locale('pt'), // Portuguese
//       ],
//       home: const ImageTranslatorScreen(),
//     );
//   }
// }
//
// class ImageTranslatorScreen extends StatefulWidget {
//   const ImageTranslatorScreen({Key? key}) : super(key: key);
//
//   @override
//   _ImageTranslatorScreenState createState() => _ImageTranslatorScreenState();
// }
//
// class _ImageTranslatorScreenState extends State<ImageTranslatorScreen> {
//   final ImagePicker _picker = ImagePicker();
//   final textRecognizer = TextRecognizer();
//   final translator = GoogleTranslator();
//
//   File? _imageFile;
//   File? _translatedImageFile;
//   String _extractedText = '';
//   String _translatedText = '';
//   bool _isProcessing = false;
//   String _targetLanguage = 'hi'; // Default target language (Hindi)
//   List<TextBlock> _textBlocks = [];
//   final GlobalKey _imageKey = GlobalKey();
//
//   // List of available languages for translation
//   final Map<String, String> _languages = {
//     'en': 'English',
//     'es': 'Spanish',
//     'hi': 'Hindi',
//     'hi-en': 'Hinglish',
//   };
//
//   @override
//   void dispose() {
//     textRecognizer.close();
//     super.dispose();
//   }
//
//   Future<void> _requestPermissions() async {
//     Map<Permission, PermissionStatus> statuses = await [
//       Permission.camera,
//       Permission.storage,
//     ].request();
//
//     if (statuses[Permission.camera] != PermissionStatus.granted ||
//         statuses[Permission.storage] != PermissionStatus.granted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Permissions not granted')),
//       );
//     }
//   }
//
//   Future<void> _getImageFromSource(ImageSource source) async {
//     await _requestPermissions();
//
//     final XFile? pickedFile = await _picker.pickImage(source: source);
//
//     if (pickedFile != null) {
//       setState(() {
//         _imageFile = File(pickedFile.path);
//         _extractedText = '';
//         _translatedText = '';
//         _isProcessing = true;
//       });
//
//       await _processImage();
//     }
//   }
//
//   Future<void> _processImage() async {
//     if (_imageFile == null) return;
//
//     try {
//       setState(() {
//         _isProcessing = true;
//         // Clear any previous translations
//         _translatedText = '';
//         _translatedImageFile = null;
//       });
//
//       // Process image with ML Kit
//       final inputImage = InputImage.fromFile(_imageFile!);
//       final recognizedText = await textRecognizer.processImage(inputImage);
//
//       setState(() {
//         _extractedText = recognizedText.text;
//         _textBlocks = recognizedText.blocks;
//       });
//
//       // Translate the extracted text
//       await _translateText();
//     } catch (e) {
//       setState(() {
//         _extractedText = 'Error: $e';
//         _isProcessing = false;
//       });
//     }
//   }
//
//   Future<void> _translateText() async {
//     if (_extractedText.isEmpty || _textBlocks.isEmpty) return;
//
//     setState(() {
//       _isProcessing = true;
//       // Clear any previous translated image when starting a new translation
//       _translatedImageFile = null;
//     });
//
//     try {
//       List<String> translatedBlocks = [];
//
//       // Translate each text block separately
//       for (var block in _textBlocks) {
//         if (_targetLanguage == 'hi-en') {
//           // Special handling for Hinglish
//           String hinglishText = await _translateBlockToHinglish(block.text);
//           translatedBlocks.add(hinglishText);
//         } else if (_targetLanguage == 'hi') {
//           // Special handling for Hindi to ensure proper display
//           final translation = await translator.translate(
//             block.text,
//             to: 'hi',
//           );
//           // Make sure Hindi characters are properly displayed
//           String processedHindi = translation.text;
//           translatedBlocks.add(processedHindi);
//         } else {
//           final translation = await translator.translate(
//             block.text,
//             to: _targetLanguage,
//           );
//           translatedBlocks.add(translation.text);
//         }
//       }
//
//       // Combine all translations for display in the UI
//       _translatedText = translatedBlocks.join('\n');
//
//       // Create the translated image
//       await _createTranslatedImage(translatedBlocks);
//
//       setState(() {
//         _isProcessing = false;
//       });
//     } catch (e) {
//       setState(() {
//         _translatedText = 'Translation error: $e';
//         _isProcessing = false;
//       });
//     }
//   }
//
//   Future<String> _translateBlockToHinglish(String text) async {
//     try {
//       // First translate to Hindi
//       final hindiTranslation = await translator.translate(
//         text,
//         to: 'hi',
//       );
//
//       // Then blend with English for common terms
//       String hinglishText = _convertToHinglish(hindiTranslation.text);
//       return hinglishText;
//     } catch (e) {
//       return 'Hinglish translation error: $e';
//     }
//   }
//
//   String _convertToHinglish(String hindiText) {
//     // This is a simplified approach to creating Hinglish
//     // A more sophisticated implementation would use NLP techniques
//
//     // Common English words to keep in English even in Hinglish
//     Map<String, String> commonEnglishTerms = {
//       'इंटरनेट': 'internet',
//       'कंप्यूटर': 'computer',
//       'मोबाइल': 'mobile',
//       'फोन': 'phone',
//       'टेक्नोलॉजी': 'technology',
//       'वेबसाइट': 'website',
//       'ऑनलाइन': 'online',
//       'ऑफलाइन': 'offline',
//       'फोटो': 'photo',
//       'वीडियो': 'video',
//       'डाउनलोड': 'download',
//       'अपलोड': 'upload',
//       'सॉफ्टवेयर': 'software',
//       'हार्डवेयर': 'hardware',
//     };
//
//     String hinglishText = hindiText;
//     commonEnglishTerms.forEach((hindi, english) {
//       hinglishText = hinglishText.replaceAll(hindi, english);
//     });
//
//     return hinglishText;
//   }
//
//   Future<void> _createTranslatedImage(List<String> translatedBlocks) async {
//     if (_imageFile == null || _textBlocks.isEmpty) return;
//
//     try {
//       // Create a temporary directory to store the translated image
//       final directory = await getTemporaryDirectory();
//       final String tempPath = '${directory.path}/translated_image.jpg';
//
//       // Load the original image
//       final File originalFile = _imageFile!;
//       final Uint8List originalBytes = await originalFile.readAsBytes();
//
//       // Use the image package to create a copy of the original image
//       final img.Image? originalImage = img.decodeImage(originalBytes);
//       if (originalImage == null) {
//         print('Failed to decode original image');
//         return;
//       }
//
//       // Create a copy of the original image that we'll work with
//       final img.Image newImage = img.copyResize(originalImage, width: originalImage.width, height: originalImage.height);
//
//       // First, analyze the original text to determine exact font sizes
//       List<double> originalTextSizes = [];
//
//       for (int i = 0; i < _textBlocks.length; i++) {
//         final block = _textBlocks[i];
//
//         if (block.boundingBox == null) continue;
//
//         // Get the bounding box for the text block
//         final Rect boundingBox = Rect.fromLTRB(
//           block.boundingBox!.left.toDouble(),
//           block.boundingBox!.top.toDouble(),
//           block.boundingBox!.right.toDouble(),
//           block.boundingBox!.bottom.toDouble(),
//         );
//
//         // Calculate estimated original font size based on text block height
//         // Typically, font size is around 70-75% of the text bounding box height
//         double estimatedFontSize = boundingBox.height * 0.72;
//
//         // Count lines of text to adjust the font size estimation
//         int lineCount = block.text.split('\n').length;
//         if (lineCount > 1) {
//           // If there are multiple lines, divide the height by the number of lines
//           // and add a small adjustment for line spacing
//           estimatedFontSize = (boundingBox.height / lineCount) * 0.85;
//         }
//
//         // Adjust based on text type (headers, normal text, etc.)
//         if (boundingBox.width > 100 && block.text.length < 15) {
//           // Likely a header, might need a bit larger font
//           estimatedFontSize *= 1.1;
//         } else if (boundingBox.width < 50 || block.text.length < 5) {
//           // Very small text bits like bullets, might need to be slightly larger
//           estimatedFontSize *= 1.2;
//         }
//
//         // Store the estimated font size for this text block
//         originalTextSizes.add(estimatedFontSize);
//       }
//
//       // Now, remove original text by filling text areas with background color
//       for (int i = 0; i < _textBlocks.length; i++) {
//         final block = _textBlocks[i];
//
//         if (block.boundingBox == null) continue;
//
//         // Get the bounding box for the text block
//         final int left = max(0, block.boundingBox!.left.toInt());
//         final int top = max(0, block.boundingBox!.top.toInt());
//         final int right = min(newImage.width - 1, block.boundingBox!.right.toInt());
//         final int bottom = min(newImage.height - 1, block.boundingBox!.bottom.toInt());
//
//         // Sample the surrounding area to get a background color
//         List<img.Pixel> backgroundSamples = [];
//
//         // Sample above (if possible)
//         if (top > 5) {
//           for (int x = left; x < right; x += 5) {
//             backgroundSamples.add(originalImage.getPixel(x, top - 5));
//           }
//         }
//
//         // Sample below (if possible)
//         if (bottom < originalImage.height - 5) {
//           for (int x = left; x < right; x += 5) {
//             backgroundSamples.add(originalImage.getPixel(x, bottom + 5));
//           }
//         }
//
//         // Sample left (if possible)
//         if (left > 5) {
//           for (int y = top; y < bottom; y += 5) {
//             backgroundSamples.add(originalImage.getPixel(left - 5, y));
//           }
//         }
//
//         // Sample right (if possible)
//         if (right < originalImage.width - 5) {
//           for (int y = top; y < bottom; y += 5) {
//             backgroundSamples.add(originalImage.getPixel(right + 5, y));
//           }
//         }
//
//         // Calculate average background color
//         int totalR = 0, totalG = 0, totalB = 0;
//
//         for (var sample in backgroundSamples) {
//           totalR += sample.r.toInt();
//           totalG += sample.g.toInt();
//           totalB += sample.b.toInt();
//         }
//
//         int avgR = backgroundSamples.isEmpty ? 255 : totalR ~/ backgroundSamples.length;
//         int avgG = backgroundSamples.isEmpty ? 255 : totalG ~/ backgroundSamples.length;
//         int avgB = backgroundSamples.isEmpty ? 255 : totalB ~/ backgroundSamples.length;
//
//         // Fill the text area with this average background color
//         img.fillRect(
//             newImage,
//             x1: left,
//             y1: top,
//             x2: right,
//             y2: bottom,
//             color: img.ColorRgb8(avgR, avgG, avgB)
//         );
//       }
//
//       // Convert to a format Flutter can work with to draw text
//       final Uint8List newImageBytes = Uint8List.fromList(img.encodePng(newImage));
//       final ui.Codec codec = await ui.instantiateImageCodec(newImageBytes);
//       final ui.FrameInfo frameInfo = await codec.getNextFrame();
//       final ui.Image uiImage = frameInfo.image;
//
//       // Setup the canvas for drawing
//       final ui.PictureRecorder recorder = ui.PictureRecorder();
//       final Canvas canvas = Canvas(recorder);
//
//       // Draw the new image (with text removed)
//       canvas.drawImage(uiImage, Offset.zero, Paint());
//
//       // Draw the translated text on the new image
//       for (int i = 0; i < _textBlocks.length && i < translatedBlocks.length; i++) {
//         final block = _textBlocks[i];
//         final translatedText = translatedBlocks[i];
//
//         if (block.boundingBox == null || i >= originalTextSizes.length) continue;
//
//         // Get the bounding box for the text block
//         final Rect boundingBox = Rect.fromLTRB(
//           block.boundingBox!.left.toDouble(),
//           block.boundingBox!.top.toDouble(),
//           block.boundingBox!.right.toDouble(),
//           block.boundingBox!.bottom.toDouble(),
//         );
//
//         // Use the estimated original font size
//         double exactFontSize = originalTextSizes[i];
//
//         // Apply language-specific adjustments (some languages need different font sizing)
//         if (_targetLanguage == 'hi') {
//           // Hindi text often needs to be slightly smaller to fit in the same space
//           exactFontSize *= 0.95;
//         } else if (_targetLanguage == 'zh-cn' || _targetLanguage == 'ja') {
//           // CJK characters often need to be slightly smaller
//           exactFontSize *= 0.9;
//         } else if (_targetLanguage == 'ar') {
//           // Arabic might need slight adjustment
//           exactFontSize *= 0.95;
//         }
//
//         // Set a reasonable minimum and maximum for readability
//         double finalFontSize = max(10.0, min(28.0, exactFontSize));
//
//         // Determine the appropriate font family based on language
//         String? fontFamily;
//         if (_targetLanguage == 'hi') {
//           // Use Google Fonts for Hindi
//           fontFamily = GoogleFonts.hind().fontFamily;
//         } else if (_targetLanguage == 'zh-cn' || _targetLanguage == 'ja') {
//           // Use a font supporting CJK characters
//           fontFamily = GoogleFonts.notoSansSc().fontFamily;
//         } else if (_targetLanguage == 'ar') {
//           // Use a font supporting Arabic
//           fontFamily = GoogleFonts.cairo().fontFamily;
//         }
//
//         // Determine text alignment based on text length and bounding box
//         ui.TextAlign textAlign = ui.TextAlign.left;
//
//         if (_targetLanguage == 'ar') {
//           textAlign = ui.TextAlign.right;
//         } else if (boundingBox.width > 100 && translatedText.length < 20) {
//           textAlign = ui.TextAlign.center;
//         }
//
//         // Create paragraph for text
//         final paragraphBuilder = ui.ParagraphBuilder(
//           ui.ParagraphStyle(
//             textAlign: textAlign,
//             fontSize: finalFontSize,
//             fontWeight: FontWeight.bold,
//             fontFamily: fontFamily,
//             height: 1.2,
//           ),
//         );
//
//         // Sample the background to determine appropriate text color
//         final int x = max(0, min(originalImage.width - 1, boundingBox.left.toInt() + boundingBox.width ~/ 2));
//         final int y = max(0, min(originalImage.height - 1, boundingBox.top.toInt() + boundingBox.height ~/ 2));
//
//         // Get background color
//         final bgPixel = newImage.getPixel(x, y);
//         final int bgR = bgPixel.r.toInt();
//         final int bgG = bgPixel.g.toInt();
//         final int bgB = bgPixel.b.toInt();
//
//         // Calculate background luminance
//         final double bgLuminance = (0.299 * bgR + 0.587 * bgG + 0.114 * bgB) / 255;
//
//         // Choose a contrasting text color
//         // Use pure black or white for maximum contrast
//         final Color textColor = bgLuminance > 0.5 ? Colors.black : Colors.white;
//
//         // Add text style with the chosen contrasting color
//         paragraphBuilder.pushStyle(ui.TextStyle(
//           color: textColor,
//           fontSize: finalFontSize,
//           fontWeight: FontWeight.bold,
//           fontFamily: fontFamily,
//         ));
//
//         paragraphBuilder.addText(translatedText);
//
//         // Layout the paragraph
//         final paragraph = paragraphBuilder.build()
//           ..layout(ui.ParagraphConstraints(width: boundingBox.width));
//
//         // Position the text exactly where the original text was
//         double textX = boundingBox.left;
//         double textY = boundingBox.top + (boundingBox.height - paragraph.height) / 2;
//
//         if (textAlign == ui.TextAlign.center) {
//           textX = boundingBox.left + (boundingBox.width - paragraph.longestLine) / 2;
//         } else if (textAlign == ui.TextAlign.right) {
//           textX = boundingBox.right - paragraph.longestLine;
//         }
//
//         // Draw the translated text
//         canvas.drawParagraph(paragraph, Offset(textX, textY));
//       }
//
//       // Convert the canvas to an image
//       final ui.Picture picture = recorder.endRecording();
//       final ui.Image renderedImage = await picture.toImage(
//         uiImage.width,
//         uiImage.height,
//       );
//       final ByteData? byteData = await renderedImage.toByteData(format: ui.ImageByteFormat.png);
//
//       if (byteData == null) {
//         print('Failed to get byte data from rendered image');
//         return;
//       }
//
//       final Uint8List uint8List = byteData.buffer.asUint8List();
//
//       // Save the image to a file
//       final File translatedImageFile = File(tempPath)
//         ..writeAsBytesSync(uint8List);
//
//       setState(() {
//         _translatedImageFile = translatedImageFile;
//       });
//     } catch (e) {
//       print('Error creating translated image: $e');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Rebuild the entire widget when language changes
//     final currentLanguage = _targetLanguage;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Image Text Translator'),
//         actions: [
//           PopupMenuButton<String>(
//             onSelected: (value) {
//               if (_targetLanguage != value) {
//                 setState(() {
//                   _targetLanguage = value;
//                   // Clear existing translated image and data
//                   _translatedImageFile = null;
//                   _translatedText = '';
//                   _isProcessing = true;
//                 });
//
//                 // Re-run the translation with the new language
//                 // if (_extractedText.isNotEmpty && _textBlocks.isNotEmpty) {
//                   // Force a rebuild of the translated image with the new language
//                   Future.delayed(Duration.zero, () {
//                     setState(() {
//                       _translateText();
//                     });
//                   });
//                 // } else {
//                 //   setState(() {
//                 //     _isProcessing = false;
//                 //   });
//                 // }
//               }
//             },
//             itemBuilder: (context) {
//               return _languages.entries.map((entry) {
//                 return PopupMenuItem<String>(
//                   value: entry.key,
//                   child: Text(entry.value),
//                 );
//               }).toList();
//             },
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16.0),
//               child: Row(
//                 children: [
//                   Text(_languages[_targetLanguage] ?? 'Language'),
//                   const Icon(Icons.arrow_drop_down),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             const SizedBox(height: 20),
//
//             // Original Image
//             Container(
//               margin: const EdgeInsets.all(16.0),
//               decoration: BoxDecoration(
//                 border: Border.all(color: Colors.grey),
//                 borderRadius: BorderRadius.circular(8.0),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Padding(
//                     padding: EdgeInsets.all(8.0),
//                     child: Text(
//                       'Original Image:',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   _imageFile != null
//                       ? Image.file(
//                     _imageFile!,
//                     height: 200,
//                     width: double.infinity,
//                     fit: BoxFit.contain,
//                   )
//                       : Container(
//                     height: 200,
//                     width: double.infinity,
//                     color: Colors.grey[200],
//                     child: const Center(
//                       child: Text('No image selected'),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Translated Image
//             Container(
//               margin: const EdgeInsets.all(16.0),
//               decoration: BoxDecoration(
//                 border: Border.all(color: Colors.blue),
//                 borderRadius: BorderRadius.circular(8.0),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Padding(
//                     padding: EdgeInsets.all(8.0),
//                     child: Text(
//                       'Translated Image:',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   _isProcessing
//                       ? Container(
//                     height: 200,
//                     width: double.infinity,
//                     color: Colors.grey[100],
//                     child: const Center(
//                       child: CircularProgressIndicator(),
//                     ),
//                   )
//                       : _translatedImageFile != null
//                       ? Image.file(
//                     _translatedImageFile!,
//                     height: 200,
//                     width: double.infinity,
//                     fit: BoxFit.contain,
//                   )
//                       : Container(
//                     height: 200,
//                     width: double.infinity,
//                     color: Colors.grey[100],
//                     child: const Center(
//                       child: Text('No translation available'),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Text Extraction and Translation Details (Collapsible)
//             ExpansionTile(
//               title: const Text('Text Details'),
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Extracted Text:',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(12.0),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(8.0),
//                         ),
//                         child: Text(_extractedText.isEmpty ? 'No text detected' : _extractedText),
//                       ),
//
//                       const SizedBox(height: 16),
//
//                       const Text(
//                         'Translated Text:',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(12.0),
//                         decoration: BoxDecoration(
//                           color: Colors.blue[50],
//                           borderRadius: BorderRadius.circular(8.0),
//                         ),
//                         child: Text(_translatedText.isEmpty
//                             ? 'No translation available'
//                             : _translatedText),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           FloatingActionButton(
//             onPressed: () => _getImageFromSource(ImageSource.camera),
//             heroTag: 'camera',
//             tooltip: 'Take a Photo',
//             child: const Icon(Icons.camera_alt),
//           ),
//           const SizedBox(height: 16),
//           FloatingActionButton(
//             onPressed: () => _getImageFromSource(ImageSource.gallery),
//             heroTag: 'gallery',
//             tooltip: 'Pick from Gallery',
//             child: const Icon(Icons.photo_library),
//           ),
//         ],
//       ),
//     );
//   }
// }
