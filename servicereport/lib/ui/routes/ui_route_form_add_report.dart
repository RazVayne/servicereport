import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';

class UiRouteFormAddReport extends StatefulWidget {
  final ClassReport classReport;
  final bool isUpdate;
  const UiRouteFormAddReport(this.classReport, this.isUpdate, {super.key});

  @override
  State<UiRouteFormAddReport> createState() => _UiRouteFormAddReportState();
}

class _UiRouteFormAddReportState extends State<UiRouteFormAddReport> {
  final _formKey = GlobalKey<FormState>();
  var _isPayed = false;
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
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();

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
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: FCard(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                spacing: 28.0,
                children: [
                  FDateField(
                    description: const Text("Service date"),
                    autovalidateMode: .onUserInteraction,
                    validator: (value) =>
                        (value != null && value.toIso8601String().isEmpty)
                        ? "Date can't be empty"
                        : null,
                    onSubmit: (value) {
                      widget.classReport.setDate(value.toIso8601String());
                    },
                    onSaved: (value) {
                      widget.classReport.setDate(value!.toIso8601String());
                    },
                    selectionControl: .managedSingle(
                      initial: DateTime.tryParse(widget.classReport.date),
                    ),
                  ),
                  FTextFormField(
                    autofocus: true,
                    description: const Text("Location"),
                    autovalidateMode: .always,
                    autofillHints: signalSqflite.locationsList,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => (value!.length > 1)
                        ? null
                        : "Field has less than 2 characters.",
                    onSubmit: (value) {
                      widget.classReport.setLocation(value);
                    },
                    onSaved: (value) {
                      widget.classReport.setLocation(value!);
                    },
                    control: .managed(
                      initial: TextEditingValue(
                        text: widget.isUpdate
                            ? widget.classReport.location
                            : '',
                      ),
                    ),
                  ),
                  FTextFormField.multiline(
                    autofocus: true,
                    description: const Text("Description"),
                    autovalidateMode: .always,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => (value!.length > 1)
                        ? null
                        : "Field has less than 2 characters.",
                    onSubmit: (value) {
                      widget.classReport.setDescription(value);
                    },
                    onSaved: (value) {
                      widget.classReport.setDescription(value!);
                    },
                    control: .managed(
                      initial: TextEditingValue(
                        text: widget.isUpdate
                            ? widget.classReport.description
                            : '',
                      ),
                    ),
                  ),
                  FTextFormField(
                    autofocus: true,
                    description: const Text("Duration"),
                    autovalidateMode: .always,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                    validator: (value) =>
                        (value!.isNotEmpty) ? null : "Field can't be empty.",
                    onSubmit: (value) {
                      widget.classReport.setDuration(int.parse(value));
                    },
                    onSaved: (value) {
                      widget.classReport.setDuration(int.parse(value!));
                    },
                    control: .managed(
                      initial: TextEditingValue(
                        text: widget.isUpdate
                            ? widget.classReport.duration.toString()
                            : '',
                      ),
                    ),
                  ),
                  FTextFormField(
                    autofocus: true,
                    description: const Text("Price"),
                    autovalidateMode: .always,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                    validator: (value) =>
                        (value!.isNotEmpty) ? null : "Field can't be empty.",
                    onSubmit: (value) {
                      widget.classReport.setPrice(int.parse(value));
                    },
                    onSaved: (value) {
                      widget.classReport.setPrice(int.parse(value!));
                    },
                    control: .managed(
                      initial: TextEditingValue(
                        text: widget.isUpdate
                            ? widget.classReport.price.toString()
                            : '',
                      ),
                    ),
                  ),
                  FormField(
                    builder: (state) => FSwitch(
                      label: const Text("Payed"),
                      value: widget.isUpdate
                          ? (widget.classReport.payed > 0 ? true : false)
                          : _isPayed,
                      onChange: (value) {
                        _isPayed = value;
                        widget.classReport.setPayed(value ? 1 : 0);
                        state.didChange(value);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
