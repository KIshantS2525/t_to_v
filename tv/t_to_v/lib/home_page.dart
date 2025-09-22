import 'package:flutter/material.dart';
import 'package:reorderables/reorderables.dart';

import 'feature_card_model.dart';
import 'main.dart';
import 'gradient_appbar.dart';

// Cards & Popups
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
    final double cardWidth = (MediaQuery.of(context).size.width / 2) - 44; // Reduced width for more spacing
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
          id: 'snapTranslate',
          frontWidget: ImageToTextTranslationFront(width: cardWidth, height: 310),
          backDescription: ImageToTextTranslationCardInfo.backDescription,
          color: ImageToTextTranslationCardInfo.cardColor,
          textColor: ImageToTextTranslationCardInfo.backTextColor,
          height: 310,
          onTap: () => _showPopup(context, const ImageToTextTranslationPopup()),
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
    final double cardWidth = (MediaQuery.of(context).size.width / 2) - 44; // Match width adjustment

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      endDrawer: Drawer(
        backgroundColor: AppColors.offWhite,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 120,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.deepNavy,
                      AppColors.softPurple,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 12),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      'Menu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.reorder, color: Colors.black87),
              title: const Text('Reorder Screen'),
              onTap: () {
                Navigator.of(context).pop();
                setState(() {
                  _isReordering = true;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border, color: Colors.black87),
              title: const Text('Favourites'),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Open favourites screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.download, color: Colors.black87),
              title: const Text('Downloads'),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Open downloads screen
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              GradientAppBar(
                leading: const Padding(
                  padding: EdgeInsets.only(left: 12.0),
                  child: Text(
                    'T2v',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                trailing: _isReordering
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

  Widget _buildCardGrid(BuildContext context, double cardWidth) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _cards.length,
      proxyDecorator: (child, index, animation) {
        return Material(
          child: child,
          elevation: 6,
          color: Colors.transparent,
        );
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
          return ReorderableDragStartListener(
            key: ValueKey(card.id),
            index: index,
            enabled: _isReordering, // Only draggable in reorder mode
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: GestureDetector(
                onTap: !_isReordering ? card.onTap : null,
                child: AbsorbPointer(
                  absorbing: _isReordering,
                  child: FlipCard(
                    frontWidget: card.frontWidget,
                    backDescription: card.backDescription,
                    color: card.color,
                    width: double.infinity,
                    height: card.height * 0.45,
                    textColor: card.textColor,
                    isFlippable: !_isReordering,
                  ),
                ),
              ),
            ),
          );
        }
    );
  }
}
