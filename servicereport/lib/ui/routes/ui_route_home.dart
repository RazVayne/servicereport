import 'package:flutter_animate/flutter_animate.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_card_home_report.dart';
import 'package:signals/signals_hooks.dart';

class UiRouteHome extends StatelessWidget {
  const UiRouteHome({super.key});

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverAppBar(
            expandedHeight: 150.0,
            flexibleSpace: FlexibleSpaceBar(
              title: SignalBuilder(
                builder: (context) => FHeader(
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
              ),
              background: Image.asset(
                "assets/cover/sliverappbar_cover.jpg",
                fit: BoxFit.cover,
              ),
            ),
          ),
        ];
      },
      body: SignalBuilder(
        builder: (context) => signalSqflite.reportsListFuture.value.map(
          data: (reportsList) {
            return Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    height: (reportsList.isNotEmpty & reportsList[0].isNotEmpty)
                        ? (MediaQuery.of(context).size.height / 2) - 16
                        : 0,
                    width: (reportsList.isNotEmpty & reportsList[0].isNotEmpty)
                        ? MediaQuery.of(context).size.width
                        : 0,
                    duration: const Duration(seconds: 1),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8.0),
                      itemCount: reportsList[0].length,
                      itemBuilder: (context, index) =>
                          UiWidgetCardHomeReport(
                                classReport: reportsList[0].elementAt(index),
                              )
                              .animate(autoPlay: true)
                              .fadeIn(duration: const Duration(seconds: 1)),
                    ),
                  ),
                  FDivider()
                      .animate(autoPlay: true)
                      .fadeIn(duration: const Duration(seconds: 1)),

                  AnimatedContainer(
                    height: (reportsList.isNotEmpty & reportsList[1].isNotEmpty)
                        ? (MediaQuery.of(context).size.height / 2) - 16
                        : 0,
                    width: (reportsList.isNotEmpty & reportsList[1].isNotEmpty)
                        ? MediaQuery.of(context).size.width
                        : 0,
                    duration: const Duration(seconds: 1),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8.0),
                      itemCount: reportsList[1].length,
                      itemBuilder: (context, index) =>
                          UiWidgetCardHomeReport(
                                classReport: reportsList[1].elementAt(index),
                              )
                              .animate(autoPlay: true)
                              .fadeIn(duration: const Duration(seconds: 1)),
                    ),
                  ),
                ],
              ),
            );
          },
          error: (err, stack) => Center(
            child: FTile(
              prefix: const Icon(FLucideIcons.bug),
              title: Text(err.toString()),
              suffix: FButton.icon(
                child: const Icon(FLucideIcons.rotateCcw),
                onPress: () {
                  signalSqflite.reportsListFuture.refresh();
                },
              ),
            ),
          ),
          loading: () => Center(child: FCircularProgress()),
        ),
      ),
    );
  }
}
