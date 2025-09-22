import 'package:flutter/material.dart';

abstract class ReorderableFrontWidget extends Widget {
  Widget getReorderWidget(double width, double height);
}
 