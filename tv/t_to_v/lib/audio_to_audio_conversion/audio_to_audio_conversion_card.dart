import 'package:flutter/material.dart';

class AudioToAudioConversionCardInfo {
  static const String frontTitle = 'VoiceSwap';
  static const String backDescription =
      'Upload an audio clip in any language and get it converted to another language, with the translated audio returned to you instantly.';
  static const Color cardColor = Color(0xFFFDD295);
  static const Color frontTextColor = Color(0xFF000000);
  static const Color backTextColor = Colors.black;
  static const String vectorAsset = 'assets/05.png';
}

class AudioToAudioConversionFront extends StatelessWidget {
  final double width;
  final double height;

  const AudioToAudioConversionFront({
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
        height: height * 0.55, // Make it more tile-like in layout
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AudioToAudioConversionCardInfo.cardColor.withAlpha(120),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AudioToAudioConversionCardInfo.cardColor.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image / Icon on the left
            Container(
              width: height * 0.35,
              height: height * 0.35,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.15),
              ),
              child: Image.asset(
                AudioToAudioConversionCardInfo.vectorAsset,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(width: 16),

            // Text content on the right
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AudioToAudioConversionCardInfo.frontTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AudioToAudioConversionCardInfo.frontTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Convert audio to any language – instantly.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AudioToAudioConversionCardInfo.frontTextColor.withOpacity(0.9),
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
