import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/prayer_times/application/prayer_settings_controller.dart';
import 'package:sakina/features/prayer_times/application/prayer_times_providers.dart';
import 'package:sakina/features/prayer_times/domain/city.dart';
import 'package:sakina/shared/widgets/app_bottom_sheet.dart';
import 'package:sakina/shared/widgets/app_state_view.dart';

Future<void> showCityPicker(BuildContext context) => showAppBottomSheet<void>(
  context,
  title: 'اختر مدينتك',
  fullHeight: true,
  builder: (_) => const _CityPicker(),
);

class _CityPicker extends ConsumerStatefulWidget {
  const _CityPicker();

  @override
  ConsumerState<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends ConsumerState<_CityPicker> {
  String _query = '';

  /// Shown while the next search runs, so the list does not blink.
  List<City>? _latest;

  Future<void> _select(City city) async {
    unawaited(ref.read(hapticsServiceProvider).selection());
    await ref.read(prayerSettingsControllerProvider.notifier).selectCity(city);
    if (mounted) Navigator.pop(context);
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
