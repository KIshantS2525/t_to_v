import 'package:flutter/material.dart';

class RecognizedText {
  /// The full text extracted from the image.
  final String text;

  /// List of text blocks with their respective positions and metadata.
  final List<TextBlock> blocks;

  /// The detected language of the text (ISO language code), or 'auto' if undetermined.
  final String language;

  /// Creates a recognized text object from extracted image text.
  RecognizedText({
    required this.text,
    required this.blocks,
    this.language = 'auto',
  });

  /// Creates an empty RecognizedText instance.
  factory RecognizedText.empty() {
    return RecognizedText(
      text: '',
      blocks: [],
      language: 'auto',
    );
  }

  /// Creates a RecognizedText from a map (useful for serialization).
  factory RecognizedText.fromMap(Map<String, dynamic> map) {
    return RecognizedText(
      text: map['text'] ?? '',
      blocks: (map['blocks'] as List?)
              ?.map((block) => TextBlock.fromMap(block))
              .toList() ??
          [],
      language: map['language'] ?? 'auto',
    );
  }

  /// Converts the RecognizedText to a map (useful for serialization).
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'blocks': blocks.map((block) => block.toMap()).toList(),
      'language': language,
    };
  }

  /// Creates a copy of this RecognizedText with the given fields replaced.
  RecognizedText copyWith({
    String? text,
    List<TextBlock>? blocks,
    String? language,
  }) {
    return RecognizedText(
      text: text ?? this.text,
      blocks: blocks ?? this.blocks,
      language: language ?? this.language,
    );
  }

  /// Whether the recognized text contains any content.
  bool get isEmpty => text.isEmpty && blocks.isEmpty;

  /// Whether the recognized text contains content.
  bool get isNotEmpty => !isEmpty;
}

/// Represents a block of text found in the image with its position.
class TextBlock {
  /// The text content of this block.
  final String text;

  /// The bounding rectangle of this text block in the image.
  final Rect boundingBox;

  /// The confidence level of the text recognition (0-1).
  final double confidence;

  /// Creates a text block with position information.
  TextBlock({
    required this.text,
    required this.boundingBox,
    this.confidence = 1.0,
  });

  /// Creates a TextBlock from a map (useful for serialization).
  factory TextBlock.fromMap(Map<String, dynamic> map) {
    return TextBlock(
      text: map['text'] ?? '',
      boundingBox: Rect.fromLTRB(
        map['left'] ?? 0.0,
        map['top'] ?? 0.0,
        map['right'] ?? 0.0,
        map['bottom'] ?? 0.0,
      ),
      confidence: map['confidence'] ?? 1.0,
    );
  }

  /// Converts the TextBlock to a map (useful for serialization).
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'left': boundingBox.left,
      'top': boundingBox.top,
      'right': boundingBox.right,
      'bottom': boundingBox.bottom,
      'confidence': confidence,
    };
  }

  /// Creates a copy of this TextBlock with the given fields replaced.
  TextBlock copyWith({
    String? text,
    Rect? boundingBox,
    double? confidence,
  }) {
    return TextBlock(
      text: text ?? this.text,
      boundingBox: boundingBox ?? this.boundingBox,
      confidence: confidence ?? this.confidence,
    );
  }
}
