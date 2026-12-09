import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:signals/signals_flutter.dart';

var pieTouchIndex = signal<int>(-1);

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
                        '/home/add_service_report',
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
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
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
                              AspectRatio(
                                aspectRatio: 1.75,
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: PieChart(
                                    PieChartData(
                                      pieTouchData: PieTouchData(
                                        touchCallback: (event, pieTouchResponse) {
                                          if (!event
                                                  .isInterestedForInteractions ||
                                              pieTouchResponse == null ||
                                              pieTouchResponse.touchedSection ==
                                                  null) {
                                            pieTouchIndex.value = -1;
                                            return;
                                          }

                                          pieTouchIndex.value = pieTouchResponse
                                              .touchedSection!
                                              .touchedSectionIndex;
                                        },
                                      ),
                                      sections: List.from(
                                        signalSqflite
                                            .unpayedLocationsValueMap
                                            .entries
                                            .map((element) {
                                              if (element.key != 'total') {
                                                return PieChartSectionData(
                                                  radius: 105.0,
                                                  value: element.value
                                                      .toDouble(),
                                                  title: element.value
                                                      .toString(),
                                                  badgePositionPercentageOffset:
                                                      1,
                                                  badgeWidget: FBadge(
                                                    child: Text(element.key),
                                                  ),
                                                );
                                              } else {
                                                return PieChartSectionData(
                                                  value: 0,
                                                );
                                              }
                                            }),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .animate(autoPlay: true)
                      .fadeIn(duration: const Duration(seconds: 1))
                : SizedBox.shrink(),
            signalSqflite.payedLocationsValueMap.isNotEmpty
                ? FCard(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            mainAxisSize: .min,
                            spacing: 8.0,
                            children: [
                              FHeader(
                                title: const Text('Payed services.'),
                                suffixes: [
                                  FBadge(
                                    child: Text(
                                      '${signalSqflite.payedLocationsValueMap['total']}',
                                    ),
                                  ),
                                ],
                              ),
                              for (final entry
                                  in signalSqflite
                                      .payedLocationsValueMap
                                      .entries)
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
                        ),
                      )
                      .animate(autoPlay: true)
                      .fadeIn(duration: const Duration(seconds: 1))
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
