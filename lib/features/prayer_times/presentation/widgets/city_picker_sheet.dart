import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/error/app_failure.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/application/gps_location_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/domain/city.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';

Future<void> showCityPicker(BuildContext context) => showAppBottomSheet<void>(
  context,
  title: 'اختر مدينتك',
  fullHeight: true,
  builder: (context) => CityPicker(onSelected: () => Navigator.pop(context)),
);

/// Search field, a few suggestions and the list. Choosing saves at once. Needs a
/// bounded height.
class CityPicker extends ConsumerStatefulWidget {
  const CityPicker({this.onSelected, super.key});

  /// Called after the choice has been saved.
  final VoidCallback? onSelected;

  @override
  ConsumerState<CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends ConsumerState<CityPicker> {
  /// Qena, Cairo, Alexandria and Makkah in `cities.json`.
  static const List<int> _suggestedIds = [27, 1, 3, 100];

  String _query = '';

  /// Shown while the next search runs, so the list does not blink.
  List<City>? _latest;

  Future<void> _select(City city) async {
    unawaited(ref.read(hapticsServiceProvider).selection());
    await ref.read(prayerSettingsControllerProvider.notifier).selectCity(city);
    if (mounted) widget.onSelected?.call();
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(citySearchProvider(_query));
    final cities = _latest = search.value ?? _latest;
    return Column(
      children: [
        TextField(
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'ابحث باسم المدينة أو المحافظة',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _GpsTile(onDetected: () => widget.onSelected?.call()),
        if (_query.trim().isEmpty && cities != null)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                for (final id in _suggestedIds)
                  for (final city in cities)
                    if (city.id == id)
                      ActionChip(
                        label: Text(city.nameAr),
                        onPressed: () => _select(city),
                      ),
              ],
            ),
          ),
        Expanded(
          child: search.hasError
              ? Center(
                  child: AppStateView(
                    icon: Icons.error_outline,
                    title: 'تعذّر تحميل المدن',
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => ref.invalidate(citySearchProvider),
                  ),
                )
              : cities == null
              ? const SizedBox.shrink()
              : cities.isEmpty
              ? const SingleChildScrollView(
                  child: AppStateView(
                    icon: Icons.location_off_outlined,
                    title: 'لا توجد مدينة بهذا الاسم',
                    message: 'جرّب أقرب مدينة كبيرة إليك.',
                  ),
                )
              : ListView.builder(
                  itemCount: cities.length,
                  itemBuilder: (_, index) => _CityTile(
                    city: cities[index],
                    onTap: () => _select(cities[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Finds the place by itself. Asks for the location permission when tapped.
class _GpsTile extends ConsumerWidget {
  const _GpsTile({required this.onDetected});

  final VoidCallback onDetected;

  static String _describe(AppFailure failure) => switch (failure.kind) {
    AppFailureKind.permissionDenied =>
      'لم يُسمح بالموقع. اختر مدينتك من القائمة.',
    AppFailureKind.serviceDisabled =>
      'الموقع مغلق في الهاتف. اضغط هنا لتشغيله.',
    _ => 'تعذّر تحديد الموقع. حاول مرة أخرى أو اختر مدينتك.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final search = ref.watch(gpsLocationControllerProvider);
    final controller = ref.read(gpsLocationControllerProvider.notifier);
    final gpsLabel = ref.watch(
      prayerSettingsControllerProvider.select(
        (s) => s.cityId == null ? s.gpsLocation?.label : null,
      ),
    );
    final failure = search.failure;
    final subtitle = search.isSearching
        ? 'جارٍ تحديد موقعك…'
        : failure != null
        ? _describe(failure)
        : gpsLabel;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      leading: Icon(Icons.my_location, color: scheme.primary),
      title: const Text('تحديد موقعي تلقائيًا'),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: search.isSearching
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : gpsLabel != null && failure == null
          ? Icon(Icons.check, color: scheme.primary)
          : null,
      onTap: search.isSearching
          ? null
          : () async {
              if (failure?.kind == AppFailureKind.serviceDisabled) {
                await controller.openLocationSettings();
                ref.invalidate(gpsLocationControllerProvider);
              } else if (await controller.detect()) {
                if (context.mounted) onDetected();
              }
            },
    );
  }
}

class _CityTile extends ConsumerWidget {
  const _CityTile({required this.city, required this.onTap});

  final City city;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = ref.watch(
      prayerSettingsControllerProvider.select((s) => s.cityId == city.id),
    );
    final region = city.regionAr;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      title: Text(city.nameAr),
      subtitle: Text(
        region == null ? city.countryNameAr : '$region، ${city.countryNameAr}',
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }
}
