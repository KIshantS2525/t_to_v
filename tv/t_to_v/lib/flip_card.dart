import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class FlipCard extends StatefulWidget {
  final String? frontTitle;
  final Widget? frontWidget;
  final String backDescription;
  final Color color;
  final double width;
  final double height;
  final Color textColor;
  final bool isFlippable;

  const FlipCard({
    this.frontTitle,
    this.frontWidget,
    required this.backDescription,
    required this.color,
    required this.width,
    required this.height,
    required this.textColor,
    this.isFlippable = true,
    Key? key,
  }) : super(key: key);

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: pi).animate(_controller);
  }

  void _flipCard() {
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: widget.isFlippable ? _flipCard : null,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final isFront = _animation.value < pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_animation.value),
            child: isFront
                ? (widget.frontWidget ??
                _CardFace(
                  text: widget.frontTitle ?? '',
                  color: widget.color,
                  width: widget.width,
                  height: widget.height,
                  textColor: widget.textColor,
                  isBack: false,
                ))
                : Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(pi),
              child: _CardFace(
                text: widget.backDescription,
                color: widget.color,
                width: widget.width,
                height: widget.height,
                textColor: widget.textColor,
                isBack: true,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final String text;
  final Color color;
  final double width;
  final double height;
  final Color textColor;
  final bool isBack;

  const _CardFace({
    required this.text,
    required this.color,
    required this.width,
    required this.height,
    required this.textColor,
    required this.isBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isBack
          ? Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13, // Smaller, lighter font for rear
                fontWeight: FontWeight.w500,
                height: 1.5,
                color: textColor,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ),
      )
          : Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 12.0),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
              shadows: [
                Shadow(
                  blurRadius: 8,
                  color: Colors.black.withOpacity(0.10),
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
