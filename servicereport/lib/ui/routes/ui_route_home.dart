import 'package:flutter_animate/flutter_animate.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_piechart.dart';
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
                      : "${signalSqflite.unpayedReportsCount.value} unpayed ${signalSqflite.unpayedReportsCount.value > 1 ? 'services' : 'service'}.",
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
                          padding: const EdgeInsets.only(
                            left: 8.0,
                            right: 8.0,
                            bottom: 12.0,
                          ),
                          child: Column(
                            mainAxisSize: .min,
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
                              UiWidgetPieChart(
                                signalSqflite.unpayedLocationsList.value,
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
                          padding: const EdgeInsets.only(
                            left: 8.0,
                            right: 8.0,
                            bottom: 12.0,
                          ),
                          child: Column(
                            mainAxisSize: .min,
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
                              UiWidgetPieChart(
                                signalSqflite.payedLocationsList.value,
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
      ).animate(autoPlay: true).fadeIn(duration: const Duration(seconds: 1)),
    );
  }
}
