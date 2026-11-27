import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/poi_model.dart';

class PoiImage extends StatelessWidget {
  const PoiImage({super.key, required this.poi, this.showCaption = true});
  final Poi poi;
  final bool showCaption;
  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext context, Object error, StackTrace? stack) =>
        Container(
          color: AppColors.line,
          alignment: Alignment.center,
          child: const Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.apartment, size: 42, color: AppColors.maroon),
            SizedBox(height: 8),
            Text('Photo coming soon')
          ]),
        );
    final image = poi.imageUrl;
    return Stack(fit: StackFit.expand, children: [
      if (image != null && image.startsWith('assets/'))
        Image.asset(image,
            fit: BoxFit.cover,
            errorBuilder: fallback,
            semanticLabel: poi.imageCaption)
      else if (image != null && Uri.tryParse(image)?.scheme == 'https')
        Image.network(image,
            fit: BoxFit.cover,
            errorBuilder: fallback,
            semanticLabel: poi.imageCaption)
      else
        fallback(context, '', null),
      if (showCaption && poi.imageCaption != null)
        Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: Colors.black54,
              child: Text(poi.imageCaption!,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
            )),
    ]);
  }
}
