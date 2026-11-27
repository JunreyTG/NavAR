import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/poi_model.dart';
import 'poi_image.dart';

class CampusGallery extends StatelessWidget {
  const CampusGallery(
      {super.key,
      required this.pois,
      required this.buildings,
      required this.onSelect});
  final List<Poi> pois;
  final bool buildings;
  final ValueChanged<Poi> onSelect;
  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Poi>>{};
    for (final poi in pois) {
      groups.putIfAbsent(buildings ? poi.building : poi.id, () => []).add(poi);
    }
    final entries = groups.values.toList();
    if (entries.isEmpty) {
      return const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.search_off, size: 48, color: AppColors.muted),
        SizedBox(height: 12),
        Text('No destinations found'),
        Text('Try another keyword or filter.')
      ]));
    }
    return LayoutBuilder(builder: (context, bounds) {
      final columns = bounds.maxWidth < 580
          ? 1
          : bounds.maxWidth < 950
              ? 2
              : 3;
      return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              mainAxisExtent: buildings ? 390 : 440),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final offices = entries[index];
            final poi = offices.first;
            void select() {
              if (!buildings) {
                onSelect(poi);
                return;
              }
              showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  builder: (sheet) => SafeArea(
                      child: ConstrainedBox(
                          constraints: BoxConstraints(
                              maxHeight: MediaQuery.sizeOf(sheet).height * .75),
                          child: ListView(
                              shrinkWrap: true,
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                              children: [
                                Text(poi.building,
                                    style: const TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 8),
                                Text(
                                    '${offices.length} offices in this building',
                                    style: const TextStyle(
                                        color: AppColors.muted)),
                                const SizedBox(height: 16),
                                for (final office in offices)
                                  ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                          Icons.meeting_room_outlined,
                                          color: AppColors.maroon),
                                      title: Text(office.name),
                                      subtitle: Text(office.floor),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () {
                                        Navigator.pop(sheet);
                                        onSelect(office);
                                      }),
                              ]))));
            }

            return Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: AppColors.line)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                    onTap: select,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              height: 175,
                              child: Stack(fit: StackFit.expand, children: [
                                PoiImage(poi: poi),
                                Positioned(
                                    top: 12,
                                    left: 12,
                                    child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                            color: AppColors.deepMaroon,
                                            borderRadius:
                                                BorderRadius.circular(20)),
                                        child: Text(
                                            poi.zone.contains('Fisheries')
                                                ? 'FISHERIES'
                                                : 'MAIN CAMPUS',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 1))))
                              ])),
                          Expanded(
                              child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            buildings
                                                ? '${offices.length} OFFICE${offices.length == 1 ? '' : 'S'}'
                                                : poi.building.toUpperCase(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 10,
                                                letterSpacing: 1.1,
                                                color: AppColors.muted,
                                                fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 7),
                                        Text(
                                            buildings ? poi.building : poi.name,
                                            maxLines: buildings ? 2 : 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: AppColors.ink,
                                                fontSize: 17,
                                                height: 1.15,
                                                fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 8),
                                        Text(
                                            buildings
                                                ? 'Explore ${offices.map((p) => p.name).join(', ')}.'
                                                : poi.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: AppColors.muted,
                                                fontSize: 12,
                                                height: 1.4)),
                                        const Spacer(),
                                        Row(children: [
                                          const Icon(Icons.layers_outlined,
                                              size: 14, color: AppColors.muted),
                                          const SizedBox(width: 5),
                                          Expanded(
                                              child: Text(
                                                  buildings
                                                      ? poi.zone
                                                      : poi.floor,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color: AppColors.muted))),
                                          TextButton(
                                              onPressed: select,
                                              child: Text(
                                                  buildings
                                                      ? 'View offices →'
                                                      : 'View destination →',
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700)))
                                        ]),
                                      ]))),
                        ])));
          });
    });
  }
}
