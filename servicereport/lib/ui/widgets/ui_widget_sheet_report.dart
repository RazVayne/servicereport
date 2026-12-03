import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_form_report.dart';

class UiWidgetSheetReport extends StatefulWidget {
  final ClassReport classReport;
  const UiWidgetSheetReport(this.classReport, {super.key});

  @override
  State<UiWidgetSheetReport> createState() => _UiWidgetSheetReportState();
}

class _UiWidgetSheetReportState extends State<UiWidgetSheetReport> {
  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: .min,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 62.0,
            child: FCard(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  spacing: 8.0,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FButton(
                      onPress: () async {
                        final deleted = await showFDialog<bool>(
                          useRootNavigator: true,
                          context: context,
                          builder: (context, style, animation) => FDialog(
                            builder: (context, style) => FHeader(
                              title: const Text("Delete this service report?"),
                              suffixes: [
                                FButton.icon(
                                  variant: .destructive,
                                  onPress: () async {
                                    if (await signalSqflite.deleteReport(
                                          widget.classReport,
                                        ) >
                                        0) {
                                      signalSqflite.reportsListFuture.reload();

                                      if (context.mounted) {
                                        showFToast(
                                          context: context,
                                          title: Text("Report deleted."),
                                        );
                                        router.pop(true);
                                      }
                                    }
                                  },
                                  child: const Icon(FLucideIcons.check),
                                ),
                                SizedBox(
                                  height: 8.0,
                                  width: 8.0,
                                  child: FDivider(axis: .vertical),
                                ),
                                FButton.icon(
                                  onPress: () => router.pop(false),
                                  child: const Icon(FLucideIcons.x),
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
                      onPress: () async {
                        if (formKey.currentState!.validate()) {
                          formKey.currentState!.save();
                          int reportInserted = await signalSqflite.updateReport(
                            widget.classReport,
                          );
                          if (context.mounted) {
                            if ((reportInserted > 0)) {
                              await signalSqflite.getReports();
                              if (context.mounted) {
                                showFToast(
                                  context: context,
                                  title: const Text("Report updated."),
                                );
                              }
                            } else {
                              showFToast(
                                context: context,
                                title: const Text("Failed to update report."),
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
            ),
          ),
          Flexible(
            child: UiWidgetFormReport(widget.classReport, true, formKey),
          ),
        ],
      ),
    );
  }
}
