import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servicereport/classes/class_report.dart';
import 'package:servicereport/main.dart';
import 'package:servicereport/ui/widgets/ui_widget_signature.dart';
import 'package:signature/signature.dart';

class UiWidgetFormReport extends StatefulWidget {
  final ClassReport classReport;
  final bool isUpdate;
  final GlobalKey<FormState> formKey;
  const UiWidgetFormReport(
    this.classReport,
    this.isUpdate,
    this.formKey, {
    super.key,
  });

  @override
  State<UiWidgetFormReport> createState() => _UiWidgetFormReportState();
}

class _UiWidgetFormReportState extends State<UiWidgetFormReport> {
  var _isPayed = false;
  final TextEditingController _locationTextEditingController =
      TextEditingController();
  final SignatureController _signatureController = SignatureController();
  Widget _signatureWidget = const Text("No signature found.");

  @override
  void initState() {
    super.initState();

    _locationTextEditingController.text = widget.isUpdate
        ? widget.classReport.location
        : '';

    if (widget.isUpdate) {
      if (widget.classReport.signature != null) {
        if (widget.classReport.signature!.isNotEmpty) {
          _signatureWidget = Image.memory(widget.classReport.signature!);
        }
      }
    } else {
      _signatureController.onDrawEnd = () async {
        widget.classReport.signature = await _signatureController.toPngBytes();
      };
      _signatureWidget = UiWidgetSignature(_signatureController);
    }
  }

  @override
  void dispose() {
    _locationTextEditingController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Form(
        key: widget.formKey,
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
                  Column(
                    mainAxisSize: .min,
                    spacing: 4.0,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        height: 32.0,
                        child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: .horizontal,
                          itemCount: signalSqflite.locationsList.length,
                          itemBuilder: (context, index) =>
                              signalSqflite.locationsList.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.only(right: 2.0),
                                  child: FButton(
                                    size: .xs,
                                    mainAxisSize: .min,
                                    onPress: () {
                                      _locationTextEditingController.text =
                                          signalSqflite.locationsList[index];
                                    },
                                    child: Text(
                                      signalSqflite.locationsList[index],
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                      FTextFormField(
                        textInputAction: .next,
                        description: const Text("Location"),
                        autovalidateMode: .onUserInteraction,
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
                          controller: _locationTextEditingController,
                        ),
                      ),
                    ],
                  ),
                  FTextFormField.multiline(
                    description: const Text("Description"),
                    autovalidateMode: .onUserInteraction,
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
                    textInputAction: .next,
                    description: const Text("Duration"),
                    autovalidateMode: .onUserInteraction,
                    keyboardType: .number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                    validator: (value) =>
                        (value!.isNotEmpty) ? null : "Field can't be empty.",
                    onSubmit: (value) {
                      if (value.isNotEmpty) {
                        widget.classReport.setDuration(int.parse(value));
                      }
                    },
                    onSaved: (value) {
                      if (value != null && value.isNotEmpty) {
                        widget.classReport.setDuration(int.parse(value));
                      }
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
                    textInputAction: .done,
                    description: const Text("Price"),
                    autovalidateMode: .onUserInteraction,
                    keyboardType: .number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                    validator: (value) =>
                        (value!.isNotEmpty) ? null : "Field can't be empty.",
                    onSubmit: (value) {
                      if (value.isNotEmpty) {
                        widget.classReport.setPrice(int.parse(value));
                      }
                    },
                    onSaved: (value) {
                      if (value != null && value.isNotEmpty) {
                        widget.classReport.setPrice(int.parse(value));
                      }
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
                  FCard(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _signatureWidget,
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
