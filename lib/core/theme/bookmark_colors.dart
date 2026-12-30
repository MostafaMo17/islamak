import 'dart:ui' show Color;

import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/theme/app_colors.dart';

extension BookmarkColors on BookmarkTag {
  Color get color => switch (this) {
    BookmarkTag.gold => AppColors.bookmarkGold,
    BookmarkTag.lapis => AppColors.bookmarkLapis,
    BookmarkTag.green => AppColors.bookmarkGreen,
    BookmarkTag.rose => AppColors.bookmarkRose,
  };
}
