import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/country_dial_code.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

Future<CountryDialCode?> showCountryPickerSheet({
  required BuildContext context,
  required CountryDialCode selected,
  List<CountryDialCode> countries = countryDialCodes,
}) {
  return showModalBottomSheet<CountryDialCode>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkCard
        : AppColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusBanner),
      ),
    ),
    builder: (sheetContext) => CountryPickerSheet(
      countries: countries,
      selected: selected,
      onSelected: (country) => Navigator.pop(sheetContext, country),
    ),
  );
}

class CountryPickerSheet extends StatefulWidget {
  final List<CountryDialCode> countries;
  final CountryDialCode selected;
  final ValueChanged<CountryDialCode> onSelected;

  const CountryPickerSheet({
    super.key,
    required this.countries,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<CountryPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CountryDialCode> get _filteredCountries {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.countries;
    }
    return widget.countries.where((country) {
      return country.name.toLowerCase().contains(query) ||
          country.isoCode.toLowerCase().contains(query) ||
          country.dialCode.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final countries = _filteredCountries;

    return SafeArea(
      top: true,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: AppSizes.radiusPill,
                  height: AppSizes.paddingXS,
                  margin: const EdgeInsets.only(
                    top: AppSizes.paddingS,
                    bottom: AppSizes.paddingXS,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.white12
                        : AppColors.segmentInactive,
                    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingL,
                  AppSizes.paddingL,
                  AppSizes.paddingL,
                  AppSizes.paddingM,
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (value) => setState(() => _query = value),
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    color: isDark ? AppColors.white : AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un pays ou un indicatif',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    prefixIcon: const Icon(
                      LucideIcons.search,
                      color: AppColors.tealTeranga,
                      size: AppSizes.iconM,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(
                              LucideIcons.xCircle,
                              color: AppColors.textMuted,
                              size: AppSizes.iconM,
                            ),
                          ),
                    filled: true,
                    fillColor: isDark
                        ? AppColors.darkBg
                        : AppColors.authInputBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingS,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.white12
                            : AppColors.authBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      borderSide: const BorderSide(
                        color: AppColors.tealTeranga,
                        width: AppSizes.authDividerHeight,
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: countries.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSizes.paddingXXL),
                        child: Text(
                          'Aucun pays trouvé',
                          style: TextStyle(
                            fontSize: AppSizes.fontBody,
                            color: isDark
                                ? AppColors.white70
                                : AppColors.textMuted,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: countries.length,
                        itemBuilder: (context, index) {
                          final country = countries[index];
                          final isSelected =
                              country.isoCode == widget.selected.isoCode;
                          return ListTile(
                            leading: SizedBox(
                              width: AppSizes.iconL,
                              height: AppSizes.iconL,
                              child: Center(
                                child: Text(
                                  country.flag,
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontSubtitle,
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              country.name,
                              style: TextStyle(
                                fontSize: AppSizes.fontBody,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isDark
                                    ? AppColors.white
                                    : AppColors.textDark,
                              ),
                            ),
                            subtitle: Text(
                              '${country.isoCode} · ${country.dialCode}',
                              style: const TextStyle(
                                fontSize: AppSizes.fontCaption,
                                color: AppColors.textMuted,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    LucideIcons.check,
                                    color: AppColors.success,
                                    size: AppSizes.iconM,
                                  )
                                : null,
                            onTap: () => widget.onSelected(country),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
