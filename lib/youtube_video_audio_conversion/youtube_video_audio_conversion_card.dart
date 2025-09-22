import 'package:flutter/material.dart';

import 'package:t_to_v/reorderable_front_widget.dart';
class YouTubeVideoAudioConversionCardInfo {
  // All info about the card
  static const String frontTitle = 'ReelRush';
  static const String backDescription =
      'Paste a YouTube video link and get a new video with the audio translated to your chosen language. Perfect for understanding content in any language, with the translated audio seamlessly integrated into the video.';
  static const Color cardColor = Color(0xFF4E5567); // Deep gray-blue
  static const Color frontTextColor = Color(0xFF000000); // Light tan
  static const Color backTextColor = Color(0xFFFBF5EB); // Light tan
  static const String vectorAsset = 'assets/0006.png';
}

class YouTubeVideoAudioConversionFront extends StatelessWidget implements ReorderableFrontWidget {
  final double width;
  final double height;

  const YouTubeVideoAudioConversionFront({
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
    shadowColor: Colors.black.withOpacity(0.10),
    child: Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: YouTubeVideoAudioConversionCardInfo.cardColor.withAlpha(120),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: YouTubeVideoAudioConversionCardInfo.cardColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon on the left, proportional size
          Container(
            width: height * 0.85,
            height: height * 0.85,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.12),
            ),
            child: Image.asset(
              YouTubeVideoAudioConversionCardInfo.vectorAsset,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 16),
          // Title on the right
          Flexible(
            child: Text(
              YouTubeVideoAudioConversionCardInfo.frontTitle,
              style: TextStyle(
                fontSize: height * 0.15,
                fontWeight: FontWeight.bold,
                color: YouTubeVideoAudioConversionCardInfo.frontTextColor,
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
      shadowColor: Colors.black.withOpacity(0.1),
      child: Container(
        width: width,
        height: height * 0.55, // Optional: adjust for more horizontal layout
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: YouTubeVideoAudioConversionCardInfo.cardColor.withAlpha(120),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: YouTubeVideoAudioConversionCardInfo.cardColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon section
            Container(
              width: height * 0.35,
              height: height * 0.35,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.12),
              ),
              child: Image.asset(
                YouTubeVideoAudioConversionCardInfo.vectorAsset,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 16),

            // Text content
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    YouTubeVideoAudioConversionCardInfo.frontTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: YouTubeVideoAudioConversionCardInfo.frontTextColor,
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
                    'Download Insta Reels & Audio in a tap.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: YouTubeVideoAudioConversionCardInfo.frontTextColor.withOpacity(0.9),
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
