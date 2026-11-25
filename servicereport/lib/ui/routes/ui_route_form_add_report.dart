import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';

class UiRouteFormAddReport extends StatefulWidget {
  const UiRouteFormAddReport({super.key});

  @override
  State<UiRouteFormAddReport> createState() => _UiRouteFormAddReportState();
}

class _UiRouteFormAddReportState extends State<UiRouteFormAddReport> {
  final _formKey = GlobalKey<FormState>();
  var _isPayed = false;
  final _classReport = ClassReport();
  int _reportInserted = 0;

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerScroll) => [
        SliverAppBar(
          title: FHeader(
            title: const Text("Add service report"),
            suffixes: [
              FButton.icon(
                child: const Icon(FLucideIcons.check),
                onPress: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    _reportInserted = await signalSqflite.insertReport(
                      _classReport,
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
                      _classReport.setDate(value.toIso8601String());
                    },
                    onSaved: (value) {
                      _classReport.setDate(value!.toIso8601String());
                    },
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
                      _classReport.setLocation(value);
                    },
                    onSaved: (value) {
                      _classReport.setLocation(value!);
                    },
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
                      _classReport.setDescription(value);
                    },
                    onSaved: (value) {
                      _classReport.setDescription(value!);
                    },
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
                      _classReport.setDuration(int.parse(value));
                    },
                    onSaved: (value) {
                      _classReport.setDuration(int.parse(value!));
                    },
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
                      _classReport.setPrice(int.parse(value));
                    },
                    onSaved: (value) {
                      _classReport.setPrice(int.parse(value!));
                    },
                  ),
                  FormField(
                    builder: (state) => FSwitch(
                      label: const Text("Payed"),
                      value: _isPayed,
                      onChange: (value) {
                        _isPayed = value;
                        _classReport.setPayed(value ? 1 : 0);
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
