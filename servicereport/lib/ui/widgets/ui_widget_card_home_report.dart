import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_sheet_report.dart';
import 'package:signals/signals_hooks.dart';

final isSelected = signal<int>(-1);

class UiWidgetCardHomeReport extends SignalWidget {
  final ClassReport classReport;
  const UiWidgetCardHomeReport({super.key, required this.classReport});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FTile(
        onPress: () {
          isSelected.value = classReport.id;
          showFSheet(
            mainAxisMaxRatio: 1.0,
            useRootNavigator: true,
            draggable: true,
            avoidBottomInset: true,
            useSafeArea: true,
            barrierDismissible: true,
            context: context,
            builder: (context) => UiWidgetSheetReport(classReport),
            side: .btt,
          );
        },
        selected: isSelected.value == classReport.id ? true : false,
        prefix: FButton.icon(
          onPress: () async {
            if (await signalSqflite.updateReportPayed(
                  classReport.id,
                  classReport.payed > 0 ? 0 : 1,
                ) >
                0) {
              signalSqflite.reportsListFuture.reload();
              classReport.payed = classReport.payed > 0 ? 0 : 1;
              if (context.mounted) {
                showFToast(context: context, title: Text("Report updated."));
              }
            }
          },
          child: Icon(
            classReport.payed > 0
                ? FLucideIcons.creditCardCheck
                : FLucideIcons.creditCardX,
            color: classReport.payed > 0 ? Colors.green : Colors.red,
          ),
        ),
        title: Text(classReport.description),
        subtitle: Text(
          '${classReport.location} - ${classReport.date.substring(0, 10)}',
        ),
        details: Text('${classReport.duration.toString()} hours = '),
        suffix: FBadge(child: Text('${classReport.price.toString()} RON')),
      ),
    );
  }
}
