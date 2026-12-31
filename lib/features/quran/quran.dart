/// Public API of the Quran feature.
library;

export 'application/last_read_provider.dart' show lastReadProvider;
export 'application/mushaf_settings_controller.dart'
    show MushafSettings, mushafSettingsControllerProvider;
export 'application/quran_library_controller.dart' show quranLibraryProvider;
export 'application/quran_providers.dart' show quranPassageProvider;
export 'domain/quran_models.dart' show QuranTarget;
export 'presentation/quran_screen.dart' show QuranScreen;
export 'presentation/tafsir_packs_screen.dart' show TafsirPacksScreen;
export 'presentation/widgets/quran_content_card.dart' show QuranContentCard;
export 'presentation/widgets/quran_passage_text.dart' show QuranPassageText;
