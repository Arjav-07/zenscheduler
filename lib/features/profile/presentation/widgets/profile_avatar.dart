import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double radius;
  const ProfileAvatar(
      {super.key, this.imageUrl, required this.name, this.radius = 40});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        imageBuilder: (_, img) =>
            CircleAvatar(radius: radius.r, backgroundImage: img),
        placeholder: (_, __) => _placeholder(),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() => CircleAvatar(
        radius: radius.r,
        backgroundColor: AppColors.primary,
        child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: AppTypography.heading2
                .copyWith(color: Colors.white, fontSize: radius.sp * 0.8)),
      );
}