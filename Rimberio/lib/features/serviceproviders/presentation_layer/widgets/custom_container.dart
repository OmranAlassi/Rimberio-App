import 'package:flutter/material.dart';

import '../../../../common/widgets/app_network_image.dart';
import '../../../../core/const/app_color.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({super.key, required this.imageUrl});
  final String imageUrl;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 363,
      width: 306,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            blurRadius: 7,
            // ignore: deprecated_member_use
            color: Color(0xFF000000).withOpacity(0.25),
            offset: Offset(1, 1),
          ),
        ],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: 3, color: AppColor.green_500),
      ),
      child: AppNetworkImage(
        imageUrl: imageUrl,
        width: 306,
        height: 363,
        borderRadius: BorderRadius.circular(11),
      ),
    );
  }
}
