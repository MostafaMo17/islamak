final class ShareCardContent {
  const ShareCardContent({
    required this.text,
    this.caption,
    this.isQuran = false,
  });

  final String text;

  /// The source, such as a surah name and ayah number.
  final String? caption;

  /// Sets the text in the Quran font.
  final bool isQuran;
}
