import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:signals/signals_flutter.dart';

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
      body: SignalBuilder(builder: (context) => Placeholder()),
    );
  }
}
