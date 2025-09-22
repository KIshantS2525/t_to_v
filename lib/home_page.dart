import 'package:flutter/material.dart';
import 'feature_card_model.dart';
import 'main.dart';
import 'gradient_appbar.dart';
import 'doc_summariser/doc_summarizercard.dart';
import 'image_to_text+translation/image_to_text+translation_card.dart';
import 'ocr/ocr_card.dart';
import 'audio_to_audio_conversion/audio_to_audio_conversion_card.dart';
import 'news_article/news_article.dart';
import 'youtube_video_audio_conversion/youtube_video_audio_conversion_card.dart';

import 'doc_summariser/doc_summarizer_popup.dart';
import 'image_to_text+translation/image_translation_popup.dart';
import 'ocr/ocr_popup.dart';
import 'audio_to_audio_conversion/audio_conversion_popup.dart';
import 'news_article/new_article_popup.dart';
import 'youtube_video_audio_conversion/youtube_popup.dart';
import 'flip_card.dart';
import 'appdrawer.dart';
import 'reorderable_front_widget.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<FeatureCardModel> _cards = [];
  bool _isReordering = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeCards());
  }

  void _initializeCards() {
    final double cardWidth = (MediaQuery.of(context).size.width / 2) - 44;
    setState(() {
      _cards.addAll([
        FeatureCardModel(
          id: 'docBrief',
          frontWidget: DocSummariserFront(width: cardWidth, height: 310),
          backDescription: DocSummariserCardInfo.backDescription,
          color: DocSummariserCardInfo.cardColor,
          textColor: DocSummariserCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const DocSummariserPopup()),
        ),
         FeatureCardModel(
          id: 'ocr',
          frontWidget: OcrFront(width: cardWidth, height: 310),
          backDescription: OcrCardInfo.backDescription,
          color: OcrCardInfo.cardColor,
          textColor: OcrCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const OcrPopup()),
        ),
        FeatureCardModel(
          id: 'snapTranslate',
          frontWidget: ImageToTextTranslationFront(width: cardWidth, height: 310),
          backDescription: ImageToTextTranslationCardInfo.backDescription,
          color: ImageToTextTranslationCardInfo.cardColor,
          textColor: ImageToTextTranslationCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const ImageToTextTranslationPopup()),
        ),
        FeatureCardModel(
          id: 'voiceSwap',
          frontWidget: AudioToAudioConversionFront(width: cardWidth, height: 310),
          backDescription: AudioToAudioConversionCardInfo.backDescription,
          color: AudioToAudioConversionCardInfo.cardColor,
          textColor: AudioToAudioConversionCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const AudioConversionPopup()),
        ),
        FeatureCardModel(
          id: 'tubeVoice',
          frontWidget: YouTubeVideoAudioConversionFront(width: cardWidth, height: 310),
          backDescription: YouTubeVideoAudioConversionCardInfo.backDescription,
          color: YouTubeVideoAudioConversionCardInfo.cardColor,
          textColor: YouTubeVideoAudioConversionCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const YoutubeAudioPopup()),
        ),
        FeatureCardModel(
          id: 'newsDigest',
          frontWidget: NewsArticleFront(width: cardWidth, height: 310),
          backDescription: NewsArticleCardInfo.backDescription,
          color: NewsArticleCardInfo.cardColor,
          textColor: NewsArticleCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const NewsArticlePopup()),
        ),
      ]);
    });
  }

  Future<void> _showPopup(BuildContext context, Widget popup) async {
    await showDialog(
      context: context,
      builder: (_) => popup,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double cardWidth = (MediaQuery.of(context).size.width / 2) - 44;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      endDrawer: AppDrawer(
        onReorderTap: () {
          setState(() {
            _isReordering = true;
          });
        },
      ),
      body: Stack(
        children: [
          Column(
            children: [
              GradientAppBar(
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Image.asset(
                    'assets/Gemini_Generated_Image_m7eb9om7eb9om7eb.png',
                    height: 60,
                    fit: BoxFit.contain,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _isReordering
                        ? TextButton(
                            onPressed: () => setState(() => _isReordering = false),
                            child: const Text("Done", style: TextStyle(color: Colors.white)),
                          )
                        : Builder(
                            builder: (context) => IconButton(
                              icon: const Icon(Icons.menu, color: Colors.white),
                              onPressed: () => Scaffold.of(context).openEndDrawer(),
                            ),
                          ),
                  ],
                ),
              ),
              Expanded(
                child: _buildCardGrid(context, cardWidth),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget _buildCardGrid(BuildContext context, double cardWidth) {
  //   return ReorderableListView.builder(
  //     padding: const EdgeInsets.all(20),
  //     itemCount: _cards.length,
  //     proxyDecorator: (child, index, animation) {
  //       return Material(
  //         child: child,
  //         elevation: 6,
  //         color: Colors.transparent,
  //       );
  //     },
  //     buildDefaultDragHandles: false,
  //     onReorder: (oldIndex, newIndex) {
  //       if (!_isReordering) return;
  //       setState(() {
  //         if (newIndex > oldIndex) newIndex -= 1;
  //         final item = _cards.removeAt(oldIndex);
  //         _cards.insert(newIndex, item);
  //       });
  //     },
  //     itemBuilder: (context, index) {
  //       final card = _cards[index];
  //       return ReorderableDragStartListener(
  //         key: ValueKey(card.id),
  //         index: index,
  //         enabled: _isReordering,
  //         child: Padding(
  //           padding: const EdgeInsets.only(bottom: 20.0),
  //           child: GestureDetector(
  //             onTap: !_isReordering ? card.onTap : null,
  //             child: AbsorbPointer(
  //               absorbing: _isReordering,
  //               child: FlipCard(
  //                 frontWidget: card.frontWidget,
  //                 backDescription: card.backDescription,
  //                 color: card.color,
  //                 width: double.infinity,
  //                 height: card.height * 0.45,
  //                 textColor: card.textColor,
  //                 isFlippable: !_isReordering,
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
  Widget _buildCardGrid(BuildContext context, double cardWidth) {
  double reorderHeightFactor = _isReordering ? 0.40 : 0.55;
  double reorderWidthFactor = _isReordering ? 1.8 : 4.0;

  return ReorderableListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _cards.length,
      proxyDecorator: (child, index, animation) {
        return child; // <-- Removes shadow while dragging
      },
      buildDefaultDragHandles: false,
      onReorder: (oldIndex, newIndex) {
        if (!_isReordering) return;
        setState(() {
          if (newIndex > oldIndex) newIndex -= 1;
          final item = _cards.removeAt(oldIndex);
          _cards.insert(newIndex, item);
        });
      },
      itemBuilder: (context, index) {
        final card = _cards[index];
        double effectiveHeight = card.height * reorderHeightFactor;
        double effectiveWidth = cardWidth * reorderWidthFactor;
        return ReorderableDragStartListener(
          key: ValueKey(card.id),
          index: index,
          enabled: _isReordering,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Center(
              child: SizedBox(
                width: effectiveWidth,
                child: GestureDetector(
                  onTap: !_isReordering ? card.onTap : null,
                  child: AbsorbPointer(
                    absorbing: _isReordering,
                    child: FlipCard(
                      frontWidget: _isReordering
                          ? card.frontWidget.getReorderWidget(effectiveWidth, effectiveHeight)
                          : card.frontWidget,
                      backDescription: card.backDescription,
                      color: card.color,
                      width: effectiveWidth,
                      height: effectiveHeight,
                      textColor: card.textColor,
                      isFlippable: !_isReordering,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
  );
}
 
}
