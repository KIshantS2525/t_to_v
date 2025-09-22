import 'package:flutter/material.dart';

import 'package:t_to_v/reorderable_front_widget.dart';
class OcrCardInfo {
  static const String frontTitle = 'ScanIt';
  static const String backDescription =
      'Open your camera to capture a document and instantly extract the text for digital use. Supports multiple languages and quick copy to clipboard.';
  static const Color cardColor = Color(0xFFFEB18F);
  static const Color frontTextColor = Color(0xFF000000);
  static const Color backTextColor = Colors.black;
  static const String vectorAsset = 'assets/001.png';
}

class OcrFront extends StatelessWidget implements ReorderableFrontWidget {
  final double width;
  final double height;

  const OcrFront({
    required this.width,
    required this.height,
    Key? key,
  }) : super(key: key);
@override
Widget getReorderWidget(double width, double height) {
  return Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(16),
    elevation: 6,
    shadowColor: Colors.black.withOpacity(0.08),
    child: Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: OcrCardInfo.cardColor.withAlpha(120),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: OcrCardInfo.cardColor.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon on the left, sized proportional to height
          Container(
            width: height * 0.85,
            height: height * 0.85,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.12),
            ),
            child: Image.asset(
              OcrCardInfo.vectorAsset,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 16),
          // Title on the right
          Flexible(
            child: Text(
              OcrCardInfo.frontTitle,
              style: TextStyle(
                fontSize: height * 0.15, // fontSize proportional to height
                fontWeight: FontWeight.bold,
                color: OcrCardInfo.frontTextColor,
              ),
              textAlign: TextAlign.left,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      child: Container(
        width: width,
        height: height * 0.55, // Adjust the fraction to get more tile-like feel
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: OcrCardInfo.cardColor.withAlpha(120),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: OcrCardInfo.cardColor.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon Section
            Container(
              width: height * 0.40,
              height: height * 0.40,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.12),
              ),
              child: Image.asset(
                OcrCardInfo.vectorAsset,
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
                    OcrCardInfo.frontTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: OcrCardInfo.frontTextColor,
                      shadows: [
                        Shadow(
                          blurRadius: 6,
                          color: Colors.black.withOpacity(0.08),
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Extract Text from Images Instantly',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: OcrCardInfo.frontTextColor.withOpacity(0.9),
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
