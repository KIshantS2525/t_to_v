import 'package:flutter/material.dart';
import 'main.dart'; // Ensure AppColors is defined/imported

class GradientAppBar extends StatelessWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? trailing;
  final double barHeight;

  const GradientAppBar({
    Key? key,
    this.leading,
    this.title,
    this.trailing,
    this.barHeight = 70.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double statusbarHeight = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: statusbarHeight),
      height: statusbarHeight + barHeight,
      child: Stack(
        children: [
          // Diagonal deep navy to soft purple gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.deepNavy2,
                  AppColors.softPurple,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          // Off white fade at the bottom for seamless transition
          // Align(
          //   alignment: Alignment.bottomCenter,
          //   child: Container(
          //     height: 10,
          //     decoration: const BoxDecoration(
          //       gradient: LinearGradient(
          //         begin: Alignment.topCenter,
          //         end: Alignment.bottomCenter,
          //         colors: [
          //           Colors.transparent,
          //           Color(0xFFF0F0F0),
          //         ],
          //         stops: [0.0, 1.0],
          //       ),
          //     ),
          //   ),
          // ),
          // Customizable row for leading, title, trailing
          Positioned.fill(
            child: Row(
              children: [
                // Leading widget (left)
                if (leading != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: leading!,
                  )
                else
                  const SizedBox(width: 48), // Space if no leading
                // Title widget (center)
                Expanded(
                  child: Center(
                    child: title ?? const SizedBox.shrink(),
                  ),
                ),
                // Trailing widget (right)
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: trailing!,
                  )
                else
                  const SizedBox(width: 48), // Space if no trailing
              ],
            ),
          ),
        ],
      ),
    );
  }
}
