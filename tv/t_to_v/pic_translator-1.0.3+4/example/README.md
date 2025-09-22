# PicTranslator

A Flutter plugin for extracting and translating text from images.


## Features

- ✅ Extract text from images using Google ML Kit
- ✅ Translate extracted text to multiple languages
- ✅ Generate images with translated text overlaid on the original image
- ✅ Ready-to-use widget with customizable UI
- ✅ Support for camera and gallery image selection
- ✅ Simple static methods for direct usage

## 🚧 Work in Progress 🚧

Please note that the image text translation feature is currently in development:

- **Text Extraction**: Functions well for most clean and clear text
- **Language Support**: Currently optimized for English source text
- **Non-English Source Languages**: Partial support, being improved
- **Translation Quality**: Depends on text clarity and language pair
- **Font Rendering**: May need adjustments for some languages

We are actively working to improve:
- Support for non-English source languages (Japanese, Chinese, Arabic, etc.)
- Text sizing algorithm for better rendering
- Multi-line text handling
- Right-to-left language support
- Font selection for different scripts

## Installation

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  pic_translator: any  # Replace with the latest version
```

## Usage

### Quick Static Methods (Direct Use)

Get text or translations directly with simple static methods:

```dart
// Extract text from an image path
String text = await PicTranslator.getTextFromImage('/path/to/image.jpg');

// Translate text from an image
String translatedText = await PicTranslator.translateTextFromImage(
  '/path/to/image.jpg',
  'es', // Target language (Spanish)
);

// Create a translated image
String translatedImagePath = await PicTranslator.createTranslatedImageFromPath(
  '/path/to/image.jpg',
  'fr', // Target language (French)
);

// Get complete translation (text + image)
SimpleTranslationResult result = await PicTranslator.translateImage(
  '/path/to/image.jpg',
  'de', // Target language (German)
);
print('Original text: ${result.originalText}');
print('Translated text: ${result.translatedText}');
print('Image path: ${result.translatedImagePath}');

// Translate and save to custom location
String savedPath = await PicTranslator.translateAndSaveImage(
  '/path/to/image.jpg',
  'it', // Target language (Italian)
  '/path/to/save/translated.jpg',
);
```

### Basic Instance Usage

```dart
import 'package:pic_translator/pic_translator.dart';

// Create an instance
final translator = PicTranslator();

// Extract text from an image
final recognizedText = await translator.extractTextFromImage(imageFile);

// Translate the text
final translatedText = await translator.translateText(
  recognizedText, 
  'es', // Target language code (Spanish in this example)
);

// Create an image with translated text
final translatedImage = await translator.createTranslatedImage(
  imageFile: imageFile,
  recognizedText: recognizedText,
  translatedBlocks: [translatedText],
  targetLanguage: 'es',
);

// Process an image from start to finish
final result = await translator.processImage(
  imageFile: imageFile,
  targetLanguage: 'fr', // French
);

// Don't forget to dispose when done
translator.dispose();
```

### Text Extraction Example

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pic_translator/pic_translator.dart';

class TextExtractionPage extends StatefulWidget {
  @override
  _TextExtractionPageState createState() => _TextExtractionPageState();
}

class _TextExtractionPageState extends State<TextExtractionPage> {
  final PicTranslator _translator = PicTranslator();
  final ImagePicker _picker = ImagePicker();
  
  File? _selectedImage;
  String _extractedText = '';
  bool _isProcessing = false;
  
  @override
  void dispose() {
    _translator.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      
      if (pickedFile == null) return;
      
      setState(() {
        _selectedImage = File(pickedFile.path);
        _extractedText = '';
        _isProcessing = true;
      });
      
      // Option 1: Using instance method
      await _extractText();
      
      // Option 2: Using static method (even simpler)
      // String text = await PicTranslator.getTextFromImage(pickedFile.path);
      // setState(() {
      //   _extractedText = text.isEmpty ? 'No text detected' : text;
      //   _isProcessing = false;
      // });
    } catch (e) {
      print('Error picking image: $e');
      setState(() {
        _isProcessing = false;
      });
    }
  }
  
  Future<void> _extractText() async {
    if (_selectedImage == null) return;
    
    try {
      // Extract text from the selected image
      final recognizedText = await _translator.extractTextFromImage(_selectedImage!);
      
      setState(() {
        _extractedText = recognizedText.text.isEmpty 
            ? 'No text detected in the image'
            : recognizedText.text;
        _isProcessing = false;
      });
    } catch (e) {
      print('Error extracting text: $e');
      setState(() {
        _extractedText = 'Error: $e';
        _isProcessing = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    // Widget implementation...
  }
}
```

### Using the Widget

```dart
import 'package:pic_translator/pic_translator.dart';

// In your build method
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: Text('Image Translator')),
    body: PicTranslatorWidget(
      initialTargetLanguage: 'es',
      onTranslationCompleted: (result) {
        print('Original text: ${result.originalText}');
        print('Translated text: ${result.translatedText}');
      },
      onError: (errorMsg) {
        print('Error: $errorMsg');
      },
    ),
  );
}
```

### Customizing the Widget

```dart
PicTranslatorWidget(
  initialTargetLanguage: 'fr',
  showTextDetails: true,
  theme: PicTranslatorTheme(
    accentColor: Colors.purple,
    primaryTextColor: Colors.black87,
    originalImageBorderColor: Colors.grey,
    translatedImageBorderColor: Colors.purple,
    imageHeight: 250.0,
  ),
  showLanguageSelector: true,
  showCameraButton: true,
  showGalleryButton: true,
  cameraButtonText: 'Take Photo',
  galleryButtonText: 'Choose Image',
)
```

## Complete Example

For a complete example that demonstrates all features, see the [example](https://github.com/yourusername/pic_translator/blob/main/example/lib/main.dart) folder on GitHub. The example includes:

- Home page with feature selection
- Text extraction demo
- Image translation demo
- Ready-to-use widget demo
- Static methods demo
- Zoom, share, and save functionality

## Available Languages

The plugin supports translation between multiple languages:

```dart
// Get all available languages
Map<String, String> languages = PicTranslator.availableLanguages;

// Example languages
// 'en': 'English'
// 'es': 'Spanish'
// 'fr': 'French'
// 'de': 'German'
// 'ja': 'Japanese'
// 'zh': 'Chinese'
// ... and more
```

## Dependencies

This plugin depends on:
- `google_ml_kit`: For text recognition
- `translator`: For text translation
- `image`: For image processing
- `path_provider`: For file management
- `permission_handler`: For handling permissions
- `image_picker`: For capturing/selecting images
- `google_fonts`: For multilingual text rendering

## Known Limitations

- Some scripts may not render properly in the translated image
- Very small text might not be detected accurately
- Complex backgrounds can affect text extraction quality
- Translation quality depends on the underlying Google Translator API
- Performance may vary based on image size and complexity

## Contributing

Contributions are welcome! If you encounter any issues or have suggestions for improvements, please create an issue or submit a pull request on the [GitHub repository](https://github.com/yourusername/pic_translator).

## License

This project is licensed under the MIT License - see the LICENSE file for details.