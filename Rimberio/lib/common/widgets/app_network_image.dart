import 'package:easy_localization/easy_localization.dart';
import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/const/app_color.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width = double.infinity,
    this.height = double.infinity,
    this.boxFit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageUrl;
  final double width;
  final double height;
  final BoxFit boxFit;
  final BorderRadius? borderRadius;

  bool get _hasUrl {
    final url = imageUrl.trim();
    if (url.isEmpty || url == 'null') return false;
    final uri = Uri.tryParse(url);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty;
  }

  Widget _missingImage() {
    return ColoredBox(
      color: const Color(0xFFF1F1F1),
      child: SizedBox(
        width: width,
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            child: Text(
              'No Images Found'.tr(),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.lato(
                color: AppColor.gray,
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = _hasUrl
        ? FancyShimmerImage(
            imageUrl: imageUrl.trim(),
            width: width,
            height: height,
            boxFit: boxFit,
            shimmerBaseColor: const Color(0xFFE6EBF2),
            shimmerHighlightColor: const Color(0xFFF6F8FB),
            shimmerBackColor: const Color(0xFFE6EBF2),
            errorWidget: _missingImage(),
          )
        : _missingImage();

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: imageWidget);
    }

    return imageWidget;
  }
}
