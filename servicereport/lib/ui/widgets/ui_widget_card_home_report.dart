import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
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
            mainAxisMaxRatio: 0.25,
            avoidBottomInset: true,
            useRootNavigator: true,
            useSafeArea: true,
            context: context,
            builder: (context) => Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: FCard(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      spacing: 8.0,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FButton(
                          variant: .destructive,
                          onPress: () async {
                            if (await signalSqflite.deleteReport(classReport) >
                                0) {
                              signalSqflite.reportsListFuture.reload();

                              if (context.mounted) {
                                showFToast(
                                  context: context,
                                  title: Text("Report deleted."),
                                );
                                router.pop();
                              }
                            }
                          },
                          prefix: const Icon(FLucideIcons.trash),
                          child: const Text("Delete"),
                        ),
                        FButton(
                          onPress: () {},
                          prefix: const Icon(FLucideIcons.toggleRight),
                          child: const Text("Payed"),
                        ),
                        FButton(
                          onPress: () {
                            context.push(
                              '/add_service_report',
                              extra: {
                                'classReport': classReport,
                                'isUpdate': true,
                              },
                            );
                          },
                          prefix: const Icon(FLucideIcons.edit),
                          child: const Text("Edit"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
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

              if (context.mounted) {
                showFToast(context: context, title: Text("Report updated."));
              }
            }
          },
          child: Icon(
            classReport.payed > 0 ? FLucideIcons.euro : FLucideIcons.handCoins,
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
