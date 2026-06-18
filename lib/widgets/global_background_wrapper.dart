import 'package:flutter/material.dart';

class GlobalBackgroundWrapper extends StatelessWidget {

  final Widget child;

  const GlobalBackgroundWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        SizedBox.expand(
          child: Image.asset(
            "assets/images/background.jpg",
            fit: BoxFit.cover,
          ),
        ),

        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.6),
              ],
            ),
          ),
        ),

        Positioned.fill(
          child: SafeArea(
            child: Material(
              type: MaterialType.transparency,
              child: child,
            ),
          ),
        ),

      ],
    );
  }
}