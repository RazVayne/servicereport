import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_form_report.dart';
import 'package:signals/signals_hooks.dart';

final isSelected = signal<int>(-1);
final formKey = GlobalKey<FormState>();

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
            mainAxisMaxRatio: 0.85,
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
                    child: Column(
                      mainAxisSize: .min,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: 42.0,
                          child: Row(
                            spacing: 8.0,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FButton(
                                onPress: () async {
                                  final deleted = await showFDialog<bool>(
                                    useRootNavigator: true,
                                    context: context,
                                    builder: (context, style, animation) =>
                                        FDialog(
                                          builder: (context, style) => FHeader(
                                            title: const Text(
                                              "Delete this service report?",
                                            ),
                                            suffixes: [
                                              FButton.icon(
                                                variant: .destructive,
                                                onPress: () async {
                                                  if (await signalSqflite
                                                          .deleteReport(
                                                            classReport,
                                                          ) >
                                                      0) {
                                                    signalSqflite
                                                        .reportsListFuture
                                                        .reload();

                                                    if (context.mounted) {
                                                      showFToast(
                                                        context: context,
                                                        title: Text(
                                                          "Report deleted.",
                                                        ),
                                                      );
                                                      router.pop(true);
                                                    }
                                                  }
                                                },
                                                child: const Icon(
                                                  FLucideIcons.check,
                                                ),
                                              ),
                                              SizedBox(
                                                height: 8.0,
                                                width: 8.0,
                                                child: FDivider(
                                                  axis: .vertical,
                                                ),
                                              ),
                                              FButton.icon(
                                                onPress: () =>
                                                    router.pop(false),
                                                child: const Icon(
                                                  FLucideIcons.x,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                  );

                                  if (context.mounted && deleted!) {
                                    router.pop();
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
                                onPress: () async {
                                  if (formKey.currentState!.validate()) {
                                    formKey.currentState!.save();
                                    int reportInserted = await signalSqflite
                                        .updateReport(classReport);
                                    if (context.mounted) {
                                      if ((reportInserted > 0)) {
                                        await signalSqflite.getReports();
                                        if (context.mounted) {
                                          showFToast(
                                            context: context,
                                            title: const Text(
                                              "Report updated.",
                                            ),
                                          );
                                        }
                                      } else {
                                        showFToast(
                                          context: context,
                                          title: const Text(
                                            "Failed to update report.",
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                prefix: const Icon(FLucideIcons.save),
                                child: const Text("Save"),
                              ),
                            ],
                          ),
                        ),
                        UiWidgetFormReport(classReport, true, formKey),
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
