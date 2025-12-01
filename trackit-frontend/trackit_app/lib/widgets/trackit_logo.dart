import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TrackItLogo extends StatelessWidget {
  final double size;
  const TrackItLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      "assets/trackit_logo.svg",
      height: size,
      width: size,
    );
  }
}
