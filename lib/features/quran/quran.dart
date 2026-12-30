/// Public API of the Quran feature.
library;

export 'application/mushaf_settings_controller.dart'
    show MushafSettings, mushafSettingsControllerProvider;
export 'application/quran_providers.dart' show quranPassageProvider;
export 'domain/quran_models.dart' show QuranTarget;
export 'presentation/quran_screen.dart' show QuranScreen;
export 'presentation/widgets/quran_content_card.dart' show QuranContentCard;
export 'presentation/widgets/quran_passage_text.dart' show QuranPassageText;
