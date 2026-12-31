import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/constants/app_constants.dart';
import 'package:sakina/core/constants/app_enums.dart';
import 'package:sakina/core/router/immersive_reading.dart';
import 'package:sakina/core/services/adhan_scheduler_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/core/theme/mushaf_theme.dart';
import 'package:sakina/features/audio/audio.dart';
import 'package:sakina/features/quran/application/mushaf_settings_controller.dart';
import 'package:sakina/features/quran/application/quran_providers.dart';
import 'package:sakina/features/quran/domain/quran_models.dart';
import 'package:sakina/features/quran/presentation/reader/auto_scroller.dart';
import 'package:sakina/features/quran/presentation/reader/ayah_sheet.dart';
import 'package:sakina/features/quran/presentation/reader/mushaf_page.dart';
import 'package:sakina/features/quran/presentation/reader/quick_jump_sheet.dart';
import 'package:sakina/features/quran/presentation/reader/quran_index_sheet.dart';
import 'package:sakina/features/quran/presentation/reader/reader_settings_sheet.dart';
import 'package:sakina/features/quran/presentation/reader/reader_toolbar.dart';
import 'package:sakina/features/quran/presentation/reader/surah_reader.dart';

/// The reader in both modes, with everything around the text: app bar, sheets,
/// full screen, auto-scroll and the screen lock.
class QuranReader extends ConsumerStatefulWidget {
  const QuranReader({
    required this.target,
    required this.onTargetReached,
    required this.isComplete,
    super.key,
  });

  /// Where a link asked to go. A new value moves the open reader.
  final QuranTarget? target;

  /// Called once [target] has been followed, so the same link works again.
  final VoidCallback onTargetReached;

  /// Whether the imported file is the whole Quran.
  final bool isComplete;

  @override
  ConsumerState<QuranReader> createState() => _QuranReaderState();
}

class _QuranReaderState extends ConsumerState<QuranReader>
    with SingleTickerProviderStateMixin {
  late final PageController _pages;
  late final AutoScroller _autoScroller;
  final Map<int, ScrollController> _pageScrollers = {};
  final ScrollController _surahScroller = ScrollController();

  late int _page;
  int? _highlightedAyahId;

  /// Being recited. A selected or searched ayah is shown instead.
  int? _playingAyahId;

  /// Only for the surah mode.
  int? _surahId;
  int? _surahStartAyahId;

  bool _isVisible = false;
  bool? _keptScreenOn;

  late final AdhanSchedulerService _platform = ref.read(
    adhanSchedulerServiceProvider,
  );

  MushafSettingsController get _settings =>
      ref.read(mushafSettingsControllerProvider.notifier);

  bool get _isPageMode =>
      ref.read(mushafSettingsControllerProvider).readingMode ==
      MushafReadingMode.page;

  @override
  void initState() {
    super.initState();
    _page =
        widget.target?.page ??
        ref.read(mushafSettingsControllerProvider).lastPage;
    _pages = PageController(initialPage: _page - 1);
    _autoScroller = AutoScroller(
      vsync: this,
      controller: () => _isPageMode ? _pageScrollers[_page] : _surahScroller,
      onEnd: _onAutoScrollEnd,
    );
    _followTarget();
  }

  @override
  void didUpdateWidget(QuranReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.target != null && widget.target != oldWidget.target) {
      _followTarget();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another tab or a screen on top hides the reader without disposing it.
    _isVisible = TickerMode.valuesOf(context).enabled;
    _updateScreenLock();
  }

  @override
  void dispose() {
    if (_keptScreenOn ?? false) _platform.setKeepScreenOn(false);
    _autoScroller.dispose();
    _pages.dispose();
    _surahScroller.dispose();
    for (final controller in _pageScrollers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Keeps the screen on only while someone is reading.
  void _updateScreenLock() {
    final keepOn =
        _isVisible && ref.read(mushafSettingsControllerProvider).keepScreenOn;
    if (keepOn == (_keptScreenOn ?? false)) return;
    _keptScreenOn = keepOn;
    _platform.setKeepScreenOn(keepOn);
  }

  // --- Moving around ---

  void _followTarget() {
    final target = widget.target;
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _goTo(target);
      if (mounted) widget.onTargetReached();
    });
  }

  Future<void> _goTo(QuranTarget target) async {
    final ayahId = target.ayahId;
    var page = target.page;
    if (page == null && ayahId != null) {
      page = (await ref.read(quranRepositoryProvider).ayah(ayahId))?.page;
      if (!mounted) return;
    }
    if (page == null) return;
    _autoScroller.stop();
    if (_isPageMode && _pages.hasClients) _pages.jumpToPage(page - 1);
    setState(() {
      _page = page!;
      _highlightedAyahId = ayahId;
      _surahId = ayahId == null ? null : ayahId ~/ 1000;
      _surahStartAyahId = ayahId;
    });
    await _settings.setLastPage(page);
  }

  void _onPageChanged(int index) {
    setState(() {
      _page = index + 1;
      _surahId = null;
    });
    _settings.setLastPage(_page);
  }

  void _onAutoScrollEnd() {
    if (_isPageMode && _page < AppConstants.totalMushafPages) {
      _pages.nextPage(duration: AppMotion.standard, curve: AppMotion.curve);
    } else {
      setState(_autoScroller.stop);
    }
  }

  void _toggleAutoScroll() {
    setState(() {
      _autoScroller.isRunning
          ? _autoScroller.stop()
          : _autoScroller.start(
              ref.read(mushafSettingsControllerProvider).autoScrollSpeedIdx,
            );
    });
  }

  /// A finger on the page takes over from the auto-scroll.
  bool _onUserScroll(UserScrollNotification notification) {
    if (_autoScroller.isRunning &&
        notification.direction != ScrollDirection.idle) {
      setState(_autoScroller.stop);
    }
    return false;
  }

  Future<void> _openIndex() async {
    final target = await showQuranIndex(context);
    if (target != null && mounted) await _goTo(target);
  }

  Future<void> _openQuickJump() async {
    final target = await showQuickJump(context);
    if (target != null && mounted) await _goTo(target);
  }

  /// The first tap in full screen only brings the controls back.
  void _onAyahTap(Ayah ayah) {
    final immersive = ref.read(immersiveReadingProvider.notifier);
    if (ref.read(immersiveReadingProvider)) {
      immersive.leave();
    } else {
      _openAyah(ayah);
    }
  }

  Future<void> _openAyah(Ayah ayah) async {
    final surah = ref.read(surahsProvider).value?[ayah.surahId];
    setState(() {
      _autoScroller.stop();
      _highlightedAyahId = ayah.id;
    });
    await showAyahSheet(context, ayah: ayah, surahName: surah?.nameAr ?? '');
    if (mounted) setState(() => _highlightedAyahId = null);
  }

  /// Turns the page with the recitation, unless the reader has gone elsewhere.
  Future<void> _followRecitation(int? previousId, int? ayahId) async {
    if (ayahId == null || !_isPageMode || !_isVisible) return;
    final repository = ref.read(quranRepositoryProvider);
    final page = (await repository.ayah(ayahId))?.page;
    final previousPage = previousId == null
        ? null
        : (await repository.ayah(previousId))?.page;
    if (!mounted || page == null || page == _page) return;
    final wasFollowing = previousPage == null || previousPage == _page;
    if (wasFollowing && page == _page + 1 && _pages.hasClients) {
      await _pages.nextPage(
        duration: AppMotion.standard,
        curve: AppMotion.curve,
      );
    }
  }

  // --- Building ---

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(mushafSettingsControllerProvider);
    final isImmersive = ref.watch(immersiveReadingProvider);
    ref
      ..listen(immersiveReadingProvider, (_, isImmersive) {
        SystemChrome.setEnabledSystemUIMode(
          isImmersive ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
        );
      })
      ..listen(mushafSettingsControllerProvider, (previous, next) {
        _updateScreenLock();
        if (previous?.autoScrollSpeedIdx != next.autoScrollSpeedIdx &&
            _autoScroller.isRunning) {
          _autoScroller.start(next.autoScrollSpeedIdx);
        }
        if (previous?.readingMode != next.readingMode) _onModeChanged();
      });

    _playingAyahId = ref.watch(playingAyahIdProvider);
    ref.listen(
      playingAyahIdProvider,
      (previous, ayahId) => _followRecitation(previous, ayahId),
    );

    final colors = MushafThemeColors.of(settings.readingTheme);
    return PopScope(
      canPop: !isImmersive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(immersiveReadingProvider.notifier).leave();
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: isImmersive
            ? null
            : AppBar(
                toolbarHeight: 48,
                backgroundColor: colors.background,
                foregroundColor: colors.ink,
                titleTextStyle: Theme.of(context).textTheme.titleMedium!
                    .copyWith(color: colors.ink),
                shape: Border(
                  bottom: BorderSide(
                    color: colors.marker.withValues(alpha: 0.3),
                  ),
                ),
                systemOverlayStyle:
                    settings.readingTheme == MushafReadingTheme.night
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                title: const Text('المصحف'),
                actions: [
                  IconButton(
                    tooltip: 'إعدادات القراءة',
                    icon: const Icon(Icons.tune_outlined),
                    onPressed: () => showReaderSettings(context),
                  ),
                ],
              ),
        body: SafeArea(
          child: NotificationListener<UserScrollNotification>(
            onNotification: _onUserScroll,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: ref.read(immersiveReadingProvider.notifier).toggle,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Column(
                    children: [
                      if (!widget.isComplete && !isImmersive)
                        const _IncompleteNotice(),
                      Expanded(
                        child: settings.readingMode == MushafReadingMode.page
                            ? _buildPages(colors, settings)
                            : _buildSurah(colors, settings.fontSize),
                      ),
                      if (!isImmersive)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: _autoScroller.isRunning
                              ? _autoScrollControls(colors)
                              : ReaderToolbar(
                                  colors: colors,
                                  onOpenIndex: _openIndex,
                                  onQuickJump: _openQuickJump,
                                  onToggleAutoScroll: _toggleAutoScroll,
                                  onFullScreen: ref
                                      .read(immersiveReadingProvider.notifier)
                                      .toggle,
                                ),
                        ),
                    ],
                  ),
                  if (isImmersive && _autoScroller.isRunning)
                    Positioned(
                      bottom: AppSpacing.lg + AppSpacing.md,
                      child: Opacity(
                        opacity: 0.9,
                        child: _autoScrollControls(colors),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _autoScrollControls(MushafThemeColors colors) =>
      AutoScrollControls(colors: colors, onStop: _toggleAutoScroll);

  Widget _buildPages(MushafThemeColors colors, MushafSettings settings) {
    return PageView.builder(
      controller: _pages,
      itemCount: AppConstants.totalMushafPages,
      // Lays out the next page before the finger moves.
      allowImplicitScrolling: true,
      onPageChanged: _onPageChanged,
      itemBuilder: (_, index) => MushafPage(
        page: index + 1,
        controller: _pageScrollers[index + 1] ??= ScrollController(),
        colors: colors,
        isPrinted: settings.printedPages,
        fontSize: settings.fontSize,
        highlightedAyahId: _highlightedAyahId ?? _playingAyahId,
        onAyahTap: _onAyahTap,
        onAyahLongPress: _openAyah,
      ),
    );
  }

  Widget _buildSurah(MushafThemeColors colors, double fontSize) {
    final first = ref.watch(pageAyahsProvider(_page)).value?.firstOrNull;
    final surahId = _surahId ?? first?.surahId;
    if (surahId == null) return const SizedBox.expand();
    // Keep the starting point: the page changes while scrolling.
    _surahId = surahId;
    _surahStartAyahId ??= first?.id;
    return SurahReader(
      surahId: surahId,
      startAyahId: _surahStartAyahId,
      controller: _surahScroller,
      colors: colors,
      fontSize: fontSize,
      highlightedAyahId: _highlightedAyahId ?? _playingAyahId,
      onAyahTap: _onAyahTap,
      onAyahLongPress: _openAyah,
      onPageReached: (page) {
        _page = page;
        _settings.setLastPage(page);
      },
      onSurahSelected: (id) => setState(() {
        _surahId = id;
        _surahStartAyahId = id * 1000 + 1;
      }),
    );
  }

  void _onModeChanged() {
    _autoScroller.stop();
    setState(() {
      _surahId = null;
      _surahStartAyahId = null;
    });
    if (_isPageMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages.hasClients) _pages.jumpToPage(_page - 1);
      });
    }
  }
}

class _IncompleteNotice extends StatelessWidget {
  const _IncompleteNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: theme.colorScheme.primaryContainer,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Text(
        'الملف المستورد لا يحتوي على المصحف كاملًا.',
        style: theme.textTheme.labelMedium!.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
