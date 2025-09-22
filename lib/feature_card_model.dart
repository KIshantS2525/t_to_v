// feature_card_model.dart

import 'package:flutter/material.dart';
import 'package:t_to_v/reorderable_front_widget.dart';

class FeatureCardModel {
  final String id;
  final ReorderableFrontWidget frontWidget;
  final String backDescription;
  final Color color;
  final Color textColor;
  final double height;
  final VoidCallback onTap;

  FeatureCardModel({
    required this.id,
    required this.frontWidget,
    required this.backDescription,
    required this.color,
    required this.textColor,
    required this.height,
    required this.onTap,
  });
}

 