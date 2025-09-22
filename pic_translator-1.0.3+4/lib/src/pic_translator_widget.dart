import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../pic_translator.dart';

/// A ready-to-use widget for image text translation
class PicTranslatorWidget extends StatefulWidget {
  /// Initial target language for translation
  final String initialTargetLanguage;

  /// Whether to show the text details expansion panel
  final bool showTextDetails;

  /// Custom theme for the widget
  final PicTranslatorTheme? theme;

  /// Callback when translation is completed
  final Function(TranslationResult)? onTranslationCompleted;

  /// Callback when an error occurs
  final Function(String)? onError;

  /// Whether to show the language selector
  final bool showLanguageSelector;

  /// Whether to show the camera button
  final bool showCameraButton;

  /// Whether to show the gallery button
  final bool showGalleryButton;

  /// Custom text for the camera button
  final String cameraButtonText;

  /// Custom text for the gallery button
  final String galleryButtonText;

  /// for Show zoom effect
  final bool showZoom;

  const PicTranslatorWidget({
    super.key,
    this.initialTargetLanguage = 'en',
    this.showTextDetails = true,
    this.theme,
    this.onTranslationCompleted,
    this.onError,
    this.showLanguageSelector = true,
    this.showCameraButton = true,
    this.showGalleryButton = true,
    this.cameraButtonText = 'Camera',
    this.galleryButtonText = 'Gallery',
    this.showZoom = false,
  });

  @override
  _PicTranslatorWidgetState createState() => _PicTranslatorWidgetState();
}

class _PicTranslatorWidgetState extends State<PicTranslatorWidget> {
  PicTranslator _translator = PicTranslator();

  File? _imageFile;
  File? _translatedImageFile;
  String _extractedText = '';
  String _translatedText = '';
  bool _isProcessing = false;
  late String _targetLanguage;
  RecognizedText? _recognizedText; // Store the recognized text for reuse

  @override
  void initState() {
    super.initState();
    _targetLanguage = widget.initialTargetLanguage;
  }

  @override
  void dispose() {
    _translator.dispose();
    _cleanupFiles();
    super.dispose();
  }

  // Delete temporary files to clean up storage
  void _cleanupFiles() {
    try {
      // Delete translated image file if it exists
      if (_translatedImageFile != null && _translatedImageFile!.existsSync()) {
        _translatedImageFile!.deleteSync();
      }
    } catch (e) {
      // Silently handle errors in cleanup
      log('Error cleaning up files: $e');
    }
  }

  // Helper method to check if translations are duplicated
  bool _areTranslationsDuplicated(List<String> translations) {
    if (translations.length <= 1) return false;

    // Check if all translations are identical
    String first = translations[0];
    for (int i = 1; i < translations.length; i++) {
      if (translations[i] != first) return false;
    }

    return true;
  }

  Future<void> _getImageFromSource(ImageSource source) async {
    // Clean up previous files
    _cleanupFiles();

    setState(() {
      _isProcessing = true;
      // Clear previous results
      _imageFile = null;
      _translatedImageFile = null;
      _extractedText = '';
      _translatedText = '';
      _recognizedText = null;
    });

    try {
      // Reset the translator for a fresh state
      _translator.dispose();
      _translator = PicTranslator();

      // Pick the image
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: source);

      if (pickedFile == null) {
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      // Set the image file - use a new file instance
      final File imageFile = File(pickedFile.path);

      setState(() {
        _imageFile = imageFile;
      });

      // Process the image
      await _processImageFile(imageFile);
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      final errorMsg = 'Error: ${e.toString()}';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }

      if (widget.onError != null) {
        widget.onError!(errorMsg);
      }
    }
  }

  Future<void> _changeLanguage(String language) async {
    if (_targetLanguage == language) return;

    // Clean up previous translation file
    if (_translatedImageFile != null && _translatedImageFile!.existsSync()) {
      try {
        _translatedImageFile!.deleteSync();
      } catch (e) {
        print('Error deleting previous translation: $e');
      }
    }

    setState(() {
      _targetLanguage = language;

      if (_imageFile != null) {
        _isProcessing = true;
        _translatedImageFile = null;
        _translatedText = '';
      }
    });

    if (_imageFile != null &&
        _imageFile!.existsSync() &&
        _recognizedText != null) {
      try {
        // Reset the translator for a fresh state
        _translator.dispose();
        _translator = PicTranslator();

        // Process the image again with the new language
        await _processImageFile(_imageFile!);
      } catch (e) {
        setState(() {
          _isProcessing = false;
        });

        final errorMsg = 'Error: ${e.toString()}';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg)),
          );
        }

        if (widget.onError != null) {
          widget.onError!(errorMsg);
        }
      }
    } else {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  // Process an image file with our custom flow
  Future<void> _processImageFile(File file) async {
    try {
      // Extract text
      final recognizedText = await _translator.extractTextFromImage(file);

      setState(() {
        _recognizedText = recognizedText;
        _extractedText = recognizedText.text;
      });

      if (recognizedText.text.isEmpty) {
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      // Translate text (as a whole, not multiple times)
      final translatedText =
          await _translator.translateText(recognizedText, _targetLanguage);

      // Create individual translations for each block
      List<String> translatedBlocks = [];

      if (recognizedText.blocks.length == 1) {
        // If there's only one block, use the whole translation for it
        translatedBlocks.add(translatedText);
      } else {
        // For multiple blocks, handle possible duplication
        for (var block in recognizedText.blocks) {
          // Translate each block individually
          String blockTranslation;
          if (_targetLanguage == 'hi-en') {
            // Special handling for Hinglish
            blockTranslation = await _translator.translateText(
                RecognizedText(text: block.text, blocks: [block]),
                _targetLanguage);
          } else {
            blockTranslation = await _translator.translateText(
                RecognizedText(text: block.text, blocks: [block]),
                _targetLanguage);
          }
          translatedBlocks.add(blockTranslation);
        }

        // Check if translations are duplicated (same translation for each block)
        if (_areTranslationsDuplicated(translatedBlocks) &&
            translatedBlocks.length > 1) {
          // Fix duplicate translations
          List<String> modifiedTranslations = List.from(translatedBlocks);
          for (int i = 1; i < modifiedTranslations.length; i++) {
            modifiedTranslations[i] = ''; // Set all but first to empty
          }
          translatedBlocks = modifiedTranslations;
        }
      }

      // Clean up previous translated image if it exists
      if (_translatedImageFile != null && _translatedImageFile!.existsSync()) {
        try {
          _translatedImageFile!.deleteSync();
        } catch (e) {
          print('Error deleting previous translation: $e');
        }
      }

      // Create translated image with the right number of blocks
      final translatedImageFile = await _translator.createTranslatedImage(
        imageFile: file,
        recognizedText: recognizedText,
        translatedBlocks: translatedBlocks,
        targetLanguage: _targetLanguage,
      );

      setState(() {
        _translatedImageFile = translatedImageFile;
        _translatedText = translatedText;
        _isProcessing = false;
      });

      if (widget.onTranslationCompleted != null) {
        widget.onTranslationCompleted!(TranslationResult(
          originalText: _extractedText,
          translatedText: translatedText,
          translatedImageFile: translatedImageFile,
        ));
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      final errorMsg = 'Error: ${e.toString()}';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }

      if (widget.onError != null) {
        widget.onError!(errorMsg);
      }
    }
  }

  // External API to process an existing image file
  Future<void> processImageFile(File file) async {
    // Clean up any previous files
    _cleanupFiles();

    setState(() {
      _isProcessing = true;
      _imageFile = file;
      _translatedImageFile = null;
      _extractedText = '';
      _translatedText = '';
      _recognizedText = null;
    });

    // Reset the translator for a fresh state
    _translator.dispose();
    _translator = PicTranslator();

    try {
      await _processImageFile(file);
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      final errorMsg = 'Error: ${e.toString()}';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }

      if (widget.onError != null) {
        widget.onError!(errorMsg);
      }
    }
  }

  // Show zoomable image view
  void _showZoomableImage(File imageFile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ZoomableImageView(imageFile: imageFile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme ?? PicTranslatorTheme();

    return Column(
      children: [
        // Language selector
        if (widget.showLanguageSelector)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Text(
                  'Target Language: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryTextColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _targetLanguage,
                    onChanged: (value) {
                      if (value != null) {
                        _changeLanguage(value);
                      }
                    },
                    items:
                        PicTranslator.availableLanguages.entries.map((entry) {
                      return DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 16),

        // Original Image
        Container(
          margin: EdgeInsets.all(theme.containerMargin),
          decoration: BoxDecoration(
            border: Border.all(color: theme.originalImageBorderColor),
            borderRadius: BorderRadius.circular(theme.borderRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Original Image:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryTextColor,
                  ),
                ),
              ),
              _imageFile != null && _imageFile!.existsSync()
                  ? Image.file(
                      _imageFile!,
                      height: theme.imageHeight,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    )
                  : Container(
                      height: theme.imageHeight,
                      width: double.infinity,
                      color: theme.placeholderColor,
                      child: Center(
                        child: Text(
                          'No image selected',
                          style: TextStyle(color: theme.secondaryTextColor),
                        ),
                      ),
                    ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Translated Image
        Container(
          margin: EdgeInsets.all(theme.containerMargin),
          decoration: BoxDecoration(
            border: Border.all(color: theme.translatedImageBorderColor),
            borderRadius: BorderRadius.circular(theme.borderRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Translated Image:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.primaryTextColor,
                      ),
                    ),
                    if (_translatedImageFile != null && widget.showZoom)
                      TextButton(
                        onPressed: () {
                          _showZoomableImage(_translatedImageFile!);
                        },
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_in, size: 16),
                            SizedBox(width: 4),
                            Text('Zoom'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _isProcessing
                  ? Container(
                      height: theme.imageHeight,
                      width: double.infinity,
                      color: theme.placeholderColor.withOpacity(0.5),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(theme.accentColor),
                        ),
                      ),
                    )
                  : _translatedImageFile != null &&
                          _translatedImageFile!.existsSync() &&
                          widget.showZoom
                      ? GestureDetector(
                          onTap: () {
                            _showZoomableImage(_translatedImageFile!);
                          },
                          child: Image.file(
                            _translatedImageFile!,
                            height: theme.imageHeight,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        )
                      : Container(
                          height: theme.imageHeight,
                          width: double.infinity,
                          color: theme.placeholderColor,
                          child: Center(
                            child: Text(
                              'No translation available',
                              style: TextStyle(color: theme.secondaryTextColor),
                            ),
                          ),
                        ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Text Details (Optional)
        if (widget.showTextDetails)
          ExpansionTile(
            title: Text(
              'Text Details',
              style: TextStyle(
                color: theme.primaryTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            collapsedIconColor: theme.accentColor,
            iconColor: theme.accentColor,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Extracted Text:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: theme.extractedTextBackgroundColor,
                        borderRadius: BorderRadius.circular(theme.borderRadius),
                      ),
                      child: Text(
                        _extractedText.isEmpty
                            ? 'No text detected'
                            : _extractedText,
                        style: TextStyle(color: theme.secondaryTextColor),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Translated Text:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: theme.translatedTextBackgroundColor,
                        borderRadius: BorderRadius.circular(theme.borderRadius),
                      ),
                      child: Text(
                        _translatedText.isEmpty
                            ? 'No translation available'
                            : _translatedText,
                        style: TextStyle(color: theme.secondaryTextColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

        const SizedBox(height: 16),

        // Action Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.showCameraButton)
              ElevatedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : () => _getImageFromSource(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: Text(widget.cameraButtonText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accentColor,
                  foregroundColor: theme.buttonTextColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(theme.borderRadius),
                  ),
                ),
              ),
            if (widget.showCameraButton && widget.showGalleryButton)
              const SizedBox(width: 16),
            if (widget.showGalleryButton)
              ElevatedButton.icon(
                onPressed: _isProcessing
                    ? null
                    : () => _getImageFromSource(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: Text(widget.galleryButtonText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accentColor,
                  foregroundColor: theme.buttonTextColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(theme.borderRadius),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// Zoomable Image View
class ZoomableImageView extends StatefulWidget {
  final File imageFile;

  const ZoomableImageView({super.key, required this.imageFile});

  @override
  State<ZoomableImageView> createState() => _ZoomableImageViewState();
}

class _ZoomableImageViewState extends State<ZoomableImageView> {
  final TransformationController _transformationController =
      TransformationController();

  // For double-tap zoom functionality
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    _doubleTapDetails = details;
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      // If already zoomed in, zoom out
      _transformationController.value = Matrix4.identity();
    } else {
      // Zoom in to the tapped point
      if (_doubleTapDetails != null) {
        final position = _doubleTapDetails!.localPosition;
        // Zoom factor
        const double scale = 3.0;

        // Create transform matrix for zooming
        final Matrix4 matrix = Matrix4.identity()
          ..translate(-position.dx * (scale - 1), -position.dy * (scale - 1))
          ..scale(scale);

        _transformationController.value = matrix;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zoom Image'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_in),
            tooltip: 'Zoom In',
            onPressed: () {
              final Matrix4 matrix = _transformationController.value.clone();
              matrix.scale(1.25);
              _transformationController.value = matrix;
            },
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            tooltip: 'Zoom Out',
            onPressed: () {
              final Matrix4 matrix = _transformationController.value.clone();
              matrix.scale(0.8);
              _transformationController.value = matrix;
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Zoom',
            onPressed: () {
              _transformationController.value = Matrix4.identity();
            },
          ),
        ],
      ),
      body: Center(
        child: GestureDetector(
          onDoubleTapDown: _handleDoubleTapDown,
          onDoubleTap: _handleDoubleTap,
          child: InteractiveViewer(
            transformationController: _transformationController,
            minScale: 0.5,
            maxScale: 5.0,
            boundaryMargin: const EdgeInsets.all(double.infinity),
            child: Image.file(
              widget.imageFile,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
