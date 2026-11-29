import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_form_report.dart';

class UiRouteFormReport extends StatefulWidget {
  final ClassReport classReport;
  final bool isUpdate;
  const UiRouteFormReport(this.classReport, this.isUpdate, {super.key});

  @override
  State<UiRouteFormReport> createState() => _UiRouteFormReportState();
}

class _UiRouteFormReportState extends State<UiRouteFormReport> {
  final formKey = GlobalKey<FormState>();
  int _reportInserted = 0;

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerScroll) => [
        SliverAppBar(
          title: FHeader(
            title: widget.isUpdate
                ? const Text('Edit service report.')
                : Text("Add service report"),
            suffixes: [
              FButton.icon(
                child: const Icon(FLucideIcons.check),
                onPress: () async {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();

                    if (widget.isUpdate) {
                      _reportInserted = await signalSqflite.updateReport(
                        widget.classReport,
                      );
                      if (context.mounted) {
                        if ((_reportInserted > 0)) {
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
                    } else {
                      _reportInserted = await signalSqflite.insertReport(
                        widget.classReport,
                      );
                      if (context.mounted) {
                        if ((_reportInserted > 0)) {
                          await signalSqflite.getReports();
                          if (context.mounted) {
                            showFToast(
                              context: context,
                              title: const Text("Report added."),
                            );
                          }
                        } else {
                          showFToast(
                            context: context,
                            title: const Text("Failed to add report."),
                          );
                        }
                      }
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ],
      body: UiWidgetFormReport(widget.classReport, widget.isUpdate, formKey),
    );
  }
}
