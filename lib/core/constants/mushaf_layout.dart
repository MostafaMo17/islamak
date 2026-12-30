import 'package:sakina/core/constants/app_constants.dart';

/// Page numbers of the standard 604-page Madani Mushaf.
abstract final class MushafLayout {
  /// First page of juz 1 to 30.
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382, //
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582, //
  ];

  static const int lastPage = AppConstants.totalMushafPages;

  static int juzStartPage(int juz) => juzStartPages[juz - 1];
}
