import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:signals/signals_flutter.dart';

class UiRouteHome extends SignalWidget {
  const UiRouteHome({super.key});

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverAppBar(
            expandedHeight: 150.0,
            flexibleSpace: FlexibleSpaceBar(
              title: FHeader(
                title: Text(
                  signalSqflite.unpayedReportsCount.value == 0
                      ? "No due services."
                      : "${signalSqflite.unpayedReportsCount.value} unpayed services.",
                ),
                suffixes: [
                  FHeaderAction(
                    icon: const Icon(FLucideIcons.plus),
                    onPress: () {
                      context.push(
                        '/add_service_report',
                        extra: {
                          'classReport': ClassReport(),
                          'isUpdate': false,
                        },
                      );
                    },
                  ),
                ],
              ),

              centerTitle: true,
              expandedTitleScale: 1,
              background: Image.asset(
                "assets/cover/sliverappbar_cover.jpg",
                fit: BoxFit.fill,
              ),
            ),
          ),
        ];
      },
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: .min,
          spacing: 8.0,
          children: [
            signalSqflite.unpayedLocationsValueMap.isNotEmpty
                ? FCard(
                    child: Column(
                      mainAxisSize: .min,
                      spacing: 8.0,
                      children: [
                        FHeader(
                          title: const Text('Unpayed services.'),
                          suffixes: [
                            FBadge(
                              child: Text(
                                '${signalSqflite.unpayedLocationsValueMap['total']}',
                              ),
                            ),
                          ],
                        ),
                        for (final entry
                            in signalSqflite.unpayedLocationsValueMap.entries)
                          if (entry.key != 'total')
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: FTile(
                                title: Text(entry.key),
                                suffix: FBadge(
                                  child: Text(entry.value.toString()),
                                ),
                              ),
                            ),
                      ],
                    ),
                  )
                : SizedBox.shrink(),
            signalSqflite.payedLocationsValueMap.isNotEmpty
                ? FCard(
                    child: Column(
                      mainAxisSize: .min,
                      spacing: 8.0,
                      children: [
                        FHeader(
                          title: const Text('Unpayed services.'),
                          suffixes: [
                            FBadge(
                              child: Text(
                                '${signalSqflite.payedLocationsValueMap['total']}',
                              ),
                            ),
                          ],
                        ),
                        for (final entry
                            in signalSqflite.payedLocationsValueMap.entries)
                          if (entry.key != 'total')
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: FTile(
                                title: Text(entry.key),
                                suffix: FBadge(
                                  child: Text(entry.value.toString()),
                                ),
                              ),
                            ),
                      ],
                    ),
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
