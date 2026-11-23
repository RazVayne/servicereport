import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:servicereport/classes/class_report.dart';

class UiWidgetCardHomeReport extends StatelessWidget {
  final ClassReport report;
  const UiWidgetCardHomeReport({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FTile(
        prefix: FButton.icon(
          onPress: () {},
          child: Icon(
            report.payed > 0 ? FLucideIcons.euro : FLucideIcons.handCoins,
          ),
        ),
        title: Text(report.description),
        subtitle: Text(report.location),
      ),
    );
  }
}
