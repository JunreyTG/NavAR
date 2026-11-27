import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class SearchFilterHeader extends StatelessWidget {
  const SearchFilterHeader({
    super.key,
    required this.searchController,
    required this.selectedZone,
    required this.zones,
    required this.onSearch,
    required this.onZoneSelected,
  });

  final TextEditingController searchController;
  final String selectedZone;
  final List<String> zones;
  final VoidCallback onSearch;
  final ValueChanged<String> onZoneSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(22),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => onSearch(),
              decoration: InputDecoration(
                hintText: 'Search office, building, or floor',
                prefixIcon: const Icon(Icons.place_outlined),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  icon: const Icon(Icons.search),
                  onPressed: onSearch,
                ),
                filled: true,
                fillColor: const Color(0xFFF6F2F4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final zone = zones[index];
                  return ChoiceChip(
                    label: Text(zone),
                    selected: selectedZone == zone,
                    selectedColor: AppTheme.maroon.withValues(alpha: 0.14),
                    checkmarkColor: AppTheme.maroon,
                    labelStyle: TextStyle(
                      color: selectedZone == zone
                          ? AppTheme.maroon
                          : Colors.black87,
                      fontWeight: selectedZone == zone
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selectedZone == zone
                          ? AppTheme.maroon
                          : Colors.black12,
                    ),
                    onSelected: (_) => onZoneSelected(zone),
                  );
                },
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemCount: zones.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
