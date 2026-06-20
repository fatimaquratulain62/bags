import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ImageHelper {
  static Widget placeholder({double? width, double? height}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        color: Colors.white,
      ),
    );
  }

  static Widget errorWidget({double? width, double? height}) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF5F5F5),
      child: const Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          color: Color(0xFFCCCCCC),
          size: 40,
        ),
      ),
    );
  }
}
