// feature_card_model.dart

import 'package:flutter/material.dart';

class FeatureCardModel {
  final String id;
  final double height;
  final Widget frontWidget;
  final String backDescription;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  FeatureCardModel({
    required this.id,
    required this.height,
    required this.frontWidget,
    required this.backDescription,
    required this.color,
    required this.textColor,
    required this.onTap,
  });
}
