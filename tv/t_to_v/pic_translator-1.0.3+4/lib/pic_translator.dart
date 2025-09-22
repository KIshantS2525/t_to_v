import 'dart:io';
import 'dart:ui' as ui;
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:translator/translator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:google_fonts/google_fonts.dart';

// Export the widget
export 'src/pic_translator_widget.dart';

/// A Flutter plugin for translating text in images.
class PicTranslator {
  /// Text recognizer from Google ML Kit
  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Translator for converting text between languages
  final GoogleTranslator _translator = GoogleTranslator();

  /// List of available languages for translation
  static const Map<String, String> availableLanguages = {
    'en': 'English',
    'es': 'Spanish',
    'hi': 'Hindi',
    'fr': 'French',
    'de': 'German',
    // 'zh': 'Chinese',
    'ja': 'Japanese',
    'ru': 'Russian',
    'ar': 'Arabic',
    'pt': 'Portuguese',
    // 'hi-en': 'Hinglish',
    'ko': 'Korean',
    'it': 'Italian',
    'nl': 'Dutch',
    'tr': 'Turkish',
    'vi': 'Vietnamese',
    'th': 'Thai',
  };

  /// Dispose resources
  void dispose() {
    _textRecognizer.close();
  }

  /// Request required permissions for camera and storage
  Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.storage,
    ].request();

    return statuses[Permission.camera] == PermissionStatus.granted &&
        statuses[Permission.storage] == PermissionStatus.granted;
  }

  /// Extract text from an image file
  Future<RecognizedText> extractTextFromImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    return recognizedText;
  }

  /// Extract text from an image file path
  Future<RecognizedText> extractTextFromPath(String imagePath) async {
    return extractTextFromImage(File(imagePath));
  }

  /// Translate recognized text to target language
  Future<String> translateText(
      RecognizedText recognizedText, String targetLanguage) async {
    if (recognizedText.text.isEmpty || recognizedText.blocks.isEmpty) {
      return '';
    }

    List<String> translatedBlocks = [];

    // Translate each text block separately
    for (var block in recognizedText.blocks) {
      if (targetLanguage == 'hi-en') {
        // Special handling for Hinglish
        String hinglishText = await _translateBlockToHinglish(block.text);
        translatedBlocks.add(hinglishText);
      } else {
        final translation = await _translator.translate(
          block.text,
          to: targetLanguage,
        );
        translatedBlocks.add(translation.text);
      }
    }

    // Combine all translations
    return translatedBlocks.join('\n');
  }

  /// Helper method to translate text to Hinglish
  Future<String> _translateBlockToHinglish(String text) async {
    try {
      // First translate to Hindi
      final hindiTranslation = await _translator.translate(
        text,
        to: 'hi',
      );

      // Then blend with English for common terms
      String hinglishText = _convertToHinglish(hindiTranslation.text);
      return hinglishText;
    } catch (e) {
      return 'Hinglish translation error: $e';
    }
  }

  /// Convert Hindi text to Hinglish by replacing common terms
  String _convertToHinglish(String hindiText) {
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
      'मैसेज': 'message',
      'कॉल': 'call',
      'ईमेल': 'email',
      'वाई-फाई': 'Wi-Fi',
      'ब्लूटूथ': 'Bluetooth',
      'स्क्रीन': 'screen',
      'कैमरा': 'camera',
    };

    String hinglishText = hindiText;
    commonEnglishTerms.forEach((hindi, english) {
      hinglishText = hinglishText.replaceAll(hindi, english);
    });

    return hinglishText;
  }

  // Add a helper method to detect duplicate translations
  bool _areTranslationsDuplicated(List<String> translations) {
    if (translations.length <= 1) return false;

    // Check if all translations are identical
    String first = translations[0];
    for (int i = 1; i < translations.length; i++) {
      if (translations[i] != first) return false;
    }

    return true;
  }

// Fix for the duplicate translation issue in the createTranslatedImage method
  Future<File> createTranslatedImage({
    required File imageFile,
    required RecognizedText recognizedText,
    required List<String>
        translatedBlocks, // This should contain one translation per text block
    required String targetLanguage,
  }) async {
    if (recognizedText.blocks.isEmpty || translatedBlocks.isEmpty) {
      throw Exception('Invalid input parameters');
    }

    // Handle duplicate translations - if all translations are the same,
    // keep only the first one and set others to empty string
    if (_areTranslationsDuplicated(translatedBlocks) &&
        translatedBlocks.length > 1) {
      List<String> modifiedTranslations = List.from(translatedBlocks);
      for (int i = 1; i < modifiedTranslations.length; i++) {
        modifiedTranslations[i] = ''; // Set all but first to empty
      }
      translatedBlocks = modifiedTranslations;
    }

    try {
      // Create a temporary directory to store the translated image
      final directory = await getTemporaryDirectory();
      final String tempPath =
          '${directory.path}/translated_image${DateTime.now()}.jpg';

      // Load the original image
      final Uint8List originalBytes = await imageFile.readAsBytes();
      final img.Image? originalImage = img.decodeImage(originalBytes);

      if (originalImage == null) {
        throw Exception('Failed to decode original image');
      }

      // Create a copy of the original image
      final img.Image newImage = img.copyResize(originalImage,
          width: originalImage.width, height: originalImage.height);

      // Analyze the original text to determine exact font sizes
      List<double> originalTextSizes = [];
      for (final block in recognizedText.blocks) {
        final Rect boundingBox = Rect.fromLTRB(
          block.boundingBox.left.toDouble(),
          block.boundingBox.top.toDouble(),
          block.boundingBox.right.toDouble(),
          block.boundingBox.bottom.toDouble(),
        );

        // Calculate estimated original font size
        double estimatedFontSize = boundingBox.height * 0.72;

        // Count lines of text to adjust the font size estimation
        int lineCount = block.text.split('\n').length;
        if (lineCount > 1) {
          estimatedFontSize = (boundingBox.height / lineCount) * 0.85;
        }

        // Adjust based on text type
        if (boundingBox.width > 100 && block.text.length < 15) {
          estimatedFontSize *= 1.1;
        } else if (boundingBox.width < 50 || block.text.length < 5) {
          estimatedFontSize *= 1.2;
        }

        originalTextSizes.add(estimatedFontSize);
      }

      // Remove original text by filling text areas with background color
      for (final block in recognizedText.blocks) {
        final int left = max(0, block.boundingBox.left.toInt());
        final int top = max(0, block.boundingBox.top.toInt());
        final int right =
            min(newImage.width - 1, block.boundingBox.right.toInt());
        final int bottom =
            min(newImage.height - 1, block.boundingBox.bottom.toInt());

        // Sample the surrounding area to get a background color
        List<img.Pixel> backgroundSamples = [];

        // Sample above
        if (top > 5) {
          for (int x = left; x < right; x += 5) {
            backgroundSamples.add(originalImage.getPixel(x, top - 5));
          }
        }

        // Sample below
        if (bottom < originalImage.height - 5) {
          for (int x = left; x < right; x += 5) {
            backgroundSamples.add(originalImage.getPixel(x, bottom + 5));
          }
        }

        // Sample left
        if (left > 5) {
          for (int y = top; y < bottom; y += 5) {
            backgroundSamples.add(originalImage.getPixel(left - 5, y));
          }
        }

        // Sample right
        if (right < originalImage.width - 5) {
          for (int y = top; y < bottom; y += 5) {
            backgroundSamples.add(originalImage.getPixel(right + 5, y));
          }
        }

        // Calculate average background color
        int totalR = 0, totalG = 0, totalB = 0;
        for (var sample in backgroundSamples) {
          totalR += sample.r.toInt();
          totalG += sample.g.toInt();
          totalB += sample.b.toInt();
        }

        int avgR = backgroundSamples.isEmpty
            ? 255
            : totalR ~/ backgroundSamples.length;
        int avgG = backgroundSamples.isEmpty
            ? 255
            : totalG ~/ backgroundSamples.length;
        int avgB = backgroundSamples.isEmpty
            ? 255
            : totalB ~/ backgroundSamples.length;

        // Fill the text area with this average background color
        img.fillRect(newImage,
            x1: left,
            y1: top,
            x2: right,
            y2: bottom,
            color: img.ColorRgb8(avgR, avgG, avgB));
      }

      // Convert to a format Flutter can work with
      final Uint8List newImageBytes =
          Uint8List.fromList(img.encodePng(newImage));
      final ui.Codec codec = await ui.instantiateImageCodec(newImageBytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image uiImage = frameInfo.image;

      // Setup the canvas for drawing
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);

      // Draw the new image (with text removed)
      canvas.drawImage(uiImage, Offset.zero, Paint());

      // Draw the translated text on the new image
      for (int i = 0;
          i < recognizedText.blocks.length && i < translatedBlocks.length;
          i++) {
        final block = recognizedText.blocks[i];
        final translatedText = translatedBlocks[i];

        if (i >= originalTextSizes.length) {
          continue;
        }

        // Get the bounding box for the text block
        final Rect boundingBox = Rect.fromLTRB(
          block.boundingBox.left.toDouble(),
          block.boundingBox.top.toDouble(),
          block.boundingBox.right.toDouble(),
          block.boundingBox.bottom.toDouble(),
        );

        // Use the estimated original font size
        double exactFontSize = originalTextSizes[i];

        // Apply language-specific adjustments
        if (targetLanguage == 'hi') {
          exactFontSize *= 0.95;
        } else if (targetLanguage == 'zh' || targetLanguage == 'ja') {
          exactFontSize *= 0.9;
        } else if (targetLanguage == 'ar') {
          exactFontSize *= 0.95;
        } else if (targetLanguage == 'th') {
          exactFontSize *= 0.92;
        }

        // Set a reasonable minimum and maximum for readability
        double finalFontSize = max(10.0, min(28.0, exactFontSize));

        // Determine the appropriate font family based on language
        String? fontFamily;
        if (targetLanguage == 'hi') {
          fontFamily = GoogleFonts.hind().fontFamily;
        } else if (targetLanguage == 'zh') {
          fontFamily = GoogleFonts.notoSansSc().fontFamily;
        } else if (targetLanguage == 'ja') {
          fontFamily = GoogleFonts.notoSansJp().fontFamily;
        } else if (targetLanguage == 'ar') {
          fontFamily = GoogleFonts.cairo().fontFamily;
        } else if (targetLanguage == 'ko') {
          fontFamily = GoogleFonts.notoSansKr().fontFamily;
        } else if (targetLanguage == 'th') {
          fontFamily = GoogleFonts.notoSansThai().fontFamily;
        }

        // Determine text alignment based on text length and bounding box
        ui.TextAlign textAlign = ui.TextAlign.left;
        if (targetLanguage == 'ar') {
          textAlign = ui.TextAlign.right;
        } else if (boundingBox.width > 100 && translatedText.length < 20) {
          textAlign = ui.TextAlign.center;
        }

        // Create paragraph for text
        final paragraphBuilder = ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textAlign: textAlign,
            fontSize: finalFontSize,
            fontWeight: FontWeight.bold,
            fontFamily: fontFamily,
            height: 1.2,
          ),
        );

        // Sample the background to determine appropriate text color
        final int x = max(
            0,
            min(originalImage.width - 1,
                boundingBox.left.toInt() + boundingBox.width ~/ 2));
        final int y = max(
            0,
            min(originalImage.height - 1,
                boundingBox.top.toInt() + boundingBox.height ~/ 2));

        // Get background color
        final bgPixel = newImage.getPixel(x, y);
        final int bgR = bgPixel.r.toInt();
        final int bgG = bgPixel.g.toInt();
        final int bgB = bgPixel.b.toInt();

        // Calculate background luminance
        final double bgLuminance =
            (0.299 * bgR + 0.587 * bgG + 0.114 * bgB) / 255;
        final Color textColor = bgLuminance > 0.5 ? Colors.black : Colors.white;

        // Add text style with the chosen contrasting color
        paragraphBuilder.pushStyle(ui.TextStyle(
          color: textColor,
          fontSize: finalFontSize,
          fontWeight: FontWeight.bold,
          fontFamily: fontFamily,
        ));

        paragraphBuilder.addText(translatedText);

        // Layout the paragraph
        final paragraph = paragraphBuilder.build()
          ..layout(ui.ParagraphConstraints(width: boundingBox.width));

        // Position the text exactly where the original text was
        double textX = boundingBox.left;
        double textY =
            boundingBox.top + (boundingBox.height - paragraph.height) / 2;

        if (textAlign == ui.TextAlign.center) {
          textX = boundingBox.left +
              (boundingBox.width - paragraph.longestLine) / 2;
        } else if (textAlign == ui.TextAlign.right) {
          textX = boundingBox.right - paragraph.longestLine;
        }

        // Draw the translated text
        canvas.drawParagraph(paragraph, Offset(textX, textY));
      }

      // Convert the canvas to an image
      final ui.Picture picture = recorder.endRecording();
      final ui.Image renderedImage = await picture.toImage(
        uiImage.width,
        uiImage.height,
      );
      final ByteData? byteData =
          await renderedImage.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('Failed to get byte data from rendered image');
      }

      final Uint8List uint8List = byteData.buffer.asUint8List();

      // Save the image to a file
      final File translatedImageFile = File(tempPath)
        ..writeAsBytesSync(uint8List);

      return translatedImageFile;
    } catch (e) {
      throw Exception('Error creating translated image: $e');
    }
  }

  /// Convenience method to process an image from start to finish
  Future<TranslationResult> processImage({
    required File imageFile,
    required String targetLanguage,
  }) async {
    // Extract text
    final recognizedText = await extractTextFromImage(imageFile);

    if (recognizedText.text.isEmpty) {
      return TranslationResult(
        originalText: '',
        translatedText: '',
        translatedImageFile: null,
      );
    }

    // Translate text
    List<String> translatedBlocks = [];

    for (var block in recognizedText.blocks) {
      if (targetLanguage == 'hi-en') {
        String hinglishText = await _translateBlockToHinglish(block.text);
        translatedBlocks.add(hinglishText);
      } else {
        final translation = await _translator.translate(
          block.text,
          to: targetLanguage,
        );
        translatedBlocks.add(translation.text);
      }
    }

    final translatedText = translatedBlocks.join('\n');

    // Create translated image
    final translatedImageFile = await createTranslatedImage(
      imageFile: imageFile,
      recognizedText: recognizedText,
      translatedBlocks: translatedBlocks,
      targetLanguage: targetLanguage,
    );

    return TranslationResult(
      originalText: recognizedText.text,
      translatedText: translatedText,
      translatedImageFile: translatedImageFile,
    );
  }

  /// Pick an image from gallery or camera and process it
  Future<TranslationResult> pickAndProcessImage({
    required ImageSource source,
    required String targetLanguage,
  }) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) {
      throw Exception('No image selected');
    }

    final File imageFile = File(pickedFile.path);

    // Save a copy of the original image
    final directory = await getTemporaryDirectory();
    final String originalPath = '${directory.path}/original_image.jpg';
    await imageFile.copy(originalPath);

    return processImage(
      imageFile: imageFile,
      targetLanguage: targetLanguage,
    );
  }

  // Add these convenience functions to your PicTranslator class

  /// Extract text from an image path
  ///
  /// Simple function to directly get text from an image path
  ///
  /// Returns the extracted text as a string
  static Future<String> getTextFromImage(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Image file not found: $imagePath');
    }

    final translator = PicTranslator();
    try {
      final recognizedText = await translator.extractTextFromImage(file);
      return recognizedText.text;
    } finally {
      translator.dispose();
    }
  }

  /// Translate text from an image path to the target language
  ///
  /// Simple function to directly get translated text from an image path
  ///
  /// Parameters:
  /// - imagePath: Path to the image file
  /// - targetLanguage: Language code for translation (e.g., 'en', 'es', 'fr')
  ///
  /// Returns the translated text as a string
  static Future<String> translateTextFromImage(
      String imagePath, String targetLanguage) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Image file not found: $imagePath');
    }

    final translator = PicTranslator();
    try {
      final recognizedText = await translator.extractTextFromImage(file);
      if (recognizedText.text.isEmpty) {
        return '';
      }

      final translatedText =
          await translator.translateText(recognizedText, targetLanguage);
      return translatedText;
    } finally {
      translator.dispose();
    }
  }

  /// Create a translated image from an image path
  ///
  /// Simple function to directly get a translated image from an image path
  ///
  /// Parameters:
  /// - imagePath: Path to the image file
  /// - targetLanguage: Language code for translation (e.g., 'en', 'es', 'fr')
  ///
  /// Returns the path to the translated image file
  static Future<String> createTranslatedImageFromPath(
      String imagePath, String targetLanguage) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Image file not found: $imagePath');
    }

    final translator = PicTranslator();
    try {
      final result = await translator.processImage(
        imageFile: file,
        targetLanguage: targetLanguage,
      );

      if (result.translatedImageFile == null) {
        throw Exception('Failed to create translated image');
      }

      return result.translatedImageFile!.path;
    } finally {
      translator.dispose();
    }
  }

  /// Complete translation function that returns all details
  ///
  /// Parameters:
  /// - imagePath: Path to the image file
  /// - targetLanguage: Language code for translation (e.g., 'en', 'es', 'fr')
  ///
  /// Returns a SimpleTranslationResult with original text, translated text,
  /// and translated image path
  static Future<SimpleTranslationResult> translateImage(
      String imagePath, String targetLanguage) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Image file not found: $imagePath');
    }

    final translator = PicTranslator();
    try {
      final result = await translator.processImage(
        imageFile: file,
        targetLanguage: targetLanguage,
      );

      return SimpleTranslationResult(
        originalText: result.originalText,
        translatedText: result.translatedText,
        translatedImagePath: result.translatedImageFile?.path,
      );
    } finally {
      translator.dispose();
    }
  }

  /// Save the translated image to a custom location
  ///
  /// Parameters:
  /// - imagePath: Path to the image file
  /// - targetLanguage: Language code for translation (e.g., 'en', 'es', 'fr')
  /// - outputPath: Custom path where to save the translated image
  ///
  /// Returns the path to the saved translated image file
  static Future<String> translateAndSaveImage(
      String imagePath, String targetLanguage, String outputPath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Image file not found: $imagePath');
    }

    final translator = PicTranslator();
    try {
      final result = await translator.processImage(
        imageFile: file,
        targetLanguage: targetLanguage,
      );

      if (result.translatedImageFile == null) {
        throw Exception('Failed to create translated image');
      }

// Copy the translated image to the desired location
      await result.translatedImageFile!.copy(outputPath);

      return outputPath;
    } finally {
      translator.dispose();
    }
  }
}

/// Result of a translation operation
class TranslationResult {
  /// The original text extracted from the image
  final String originalText;

  /// The translated text
  final String translatedText;

  /// File containing the image with translated text overlaid
  final File? translatedImageFile;

  TranslationResult({
    required this.originalText,
    required this.translatedText,
    required this.translatedImageFile,
  });
}

/// Theme for customizing the appearance of the PicTranslatorWidget
class PicTranslatorTheme {
  /// Primary color used for accents and highlights
  final Color accentColor;

  /// Color for primary text
  final Color primaryTextColor;

  /// Color for secondary text
  final Color secondaryTextColor;

  /// Color for button text
  final Color buttonTextColor;

  /// Border color for original image container
  final Color originalImageBorderColor;

  /// Border color for translated image container
  final Color translatedImageBorderColor;

  /// Background color for extracted text container
  final Color extractedTextBackgroundColor;

  /// Background color for translated text container
  final Color translatedTextBackgroundColor;

  /// Background color for placeholder areas
  final Color placeholderColor;

  /// Margin around containers
  final double containerMargin;

  /// Border radius for rounded corners
  final double borderRadius;

  /// Height for image containers
  final double imageHeight;

  PicTranslatorTheme({
    this.accentColor = Colors.blue,
    this.primaryTextColor = Colors.black87,
    this.secondaryTextColor = Colors.black54,
    this.buttonTextColor = Colors.white,
    this.originalImageBorderColor = Colors.grey,
    this.translatedImageBorderColor = Colors.blue,
    this.extractedTextBackgroundColor = const Color(0xFFF5F5F5),
    this.translatedTextBackgroundColor = const Color(0xFFE3F2FD),
    this.placeholderColor = const Color(0xFFEEEEEE),
    this.containerMargin = 16.0,
    this.borderRadius = 8.0,
    this.imageHeight = 200.0,
  });
}

/// A simplified translation result class for direct-use functions
class SimpleTranslationResult {
  /// The original text extracted from the image
  final String originalText;

  /// The translated text
  final String translatedText;

  /// Path to the translated image file (may be null if translation failed)
  final String? translatedImagePath;

  SimpleTranslationResult({
    required this.originalText,
    required this.translatedText,
    this.translatedImagePath,
  });
}
