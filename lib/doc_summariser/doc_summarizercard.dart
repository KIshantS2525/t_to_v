import 'package:flutter/material.dart';
import 'package:t_to_v/reorderable_front_widget.dart';
class DocSummariserCardInfo {
  static const String frontTitle = 'DocBrief';
  static const String backDescription =
      'Upload a PDF and instantly get a concise summary or key points to quickly understand the gist of your document.';
  static const Color cardColor = Color(0xFF8E97FD);
  static const Color frontTextColor = Color(0xFF000000);
  static const Color backTextColor = Colors.black;
  static const String vectorAsset = 'assets/04.png';
}

class DocSummariserFront extends StatelessWidget implements ReorderableFrontWidget  {
  final double width;
  final double height;

  const DocSummariserFront({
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
        color: DocSummariserCardInfo.cardColor.withAlpha(120),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: DocSummariserCardInfo.cardColor.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon on the left, size proportional to card height
          Container(
            width: height * 0.85,
            height: height * 0.85,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
            ),
            child: Image.asset(
              DocSummariserCardInfo.vectorAsset,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 16),
          // Title on the right
          Flexible(
            child: Text(
              DocSummariserCardInfo.frontTitle,
              style: TextStyle(
                fontSize: height * 0.15,
                fontWeight: FontWeight.bold,
                color: DocSummariserCardInfo.frontTextColor,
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
        height: height * 0.55, // ⬅️ More horizontal rectangle
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: DocSummariserCardInfo.cardColor.withAlpha(120),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: DocSummariserCardInfo.cardColor.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon Section
            Container(
              width: height * 0.35, // keep image properly sized
              height: height * 0.35,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.15),
              ),
              child: Image.asset(
                DocSummariserCardInfo.vectorAsset,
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
                    DocSummariserCardInfo.frontTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: DocSummariserCardInfo.frontTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Summarize PDFs in Seconds.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: DocSummariserCardInfo.frontTextColor.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
