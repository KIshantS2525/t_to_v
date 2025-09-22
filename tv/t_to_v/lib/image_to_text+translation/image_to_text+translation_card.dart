import 'package:flutter/material.dart';

class ImageToTextTranslationCardInfo {
  // All info about the card
  static const String frontTitle = 'Snap\nTranslate';
  static const String backDescription =
      'Open your camera, capture an image with text (e.g., Japanese), and instantly translate it to your chosen language. The translated text is placed at the same spot in the image for seamless understanding.';
  static const Color cardColor = Color(0xFFFA6E5A);
  static const Color frontTextColor = Color(0xFF000000);
  static const Color backTextColor = Colors.black;
  static const String vectorAsset = 'assets/03.png';
}

class ImageToTextTranslationFront extends StatelessWidget {
  final double width;
  final double height;

  const ImageToTextTranslationFront({
    required this.width,
    required this.height,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      child: Container(
        width: width,
        height: height * 0.55, // Make it horizontally rectangular
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: ImageToTextTranslationCardInfo.cardColor.withAlpha(120),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ImageToTextTranslationCardInfo.cardColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon Section
            Container(
              width: height * 0.35,
              height: height * 0.35,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ImageToTextTranslationCardInfo.cardColor.withOpacity(0.2),
              ),
              child: Image.asset(
                ImageToTextTranslationCardInfo.vectorAsset,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 16),
            // Text Content
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ImageToTextTranslationCardInfo.frontTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ImageToTextTranslationCardInfo.frontTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Capture. Translate. Understand.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: ImageToTextTranslationCardInfo.frontTextColor.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
