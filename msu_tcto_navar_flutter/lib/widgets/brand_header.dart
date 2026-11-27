import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.light = false});
  final bool light;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: light ? Colors.white12 : AppColors.maroon,
                borderRadius: BorderRadius.circular(12)),
            child: Image.asset('assets/brand/navar-logo.png',
                semanticLabel: 'NavAR logo', fit: BoxFit.contain)),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('NavAR',
              style: TextStyle(
                  color: light ? Colors.white : AppColors.maroon,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1)),
          Text('MSU · TCTO CAMPUS WAYFINDING',
              style: TextStyle(
                  color: light ? Colors.white70 : AppColors.muted,
                  fontSize: 9,
                  letterSpacing: 1.1)),
        ])),
      ]);
}
