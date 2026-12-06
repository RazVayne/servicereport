import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:signature/signature.dart';

class UiWidgetSignature extends StatelessWidget {
  final SignatureController signatureController;
  const UiWidgetSignature(this.signatureController, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      spacing: 8.0,
      children: [
        Signature(
          controller: signatureController,
          height: 150,
          width: MediaQuery.of(context).size.width - 24,
          key: const Key('signatureWidget'),
        ),
        Row(
          mainAxisSize: .min,
          spacing: 8.0,
          crossAxisAlignment: .center,
          children: [
            FButton.icon(
              onPress: () => signatureController.undo(),
              child: const Icon(FLucideIcons.undo),
            ),
            FButton.icon(
              onPress: () => signatureController.clear(),
              child: const Icon(FLucideIcons.x),
            ),
            FButton.icon(
              onPress: () => signatureController.redo(),
              child: const Icon(FLucideIcons.redo),
            ),
          ],
        ),
      ],
    );
  }
}
