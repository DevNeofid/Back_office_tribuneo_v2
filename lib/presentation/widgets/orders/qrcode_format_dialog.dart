import 'package:flutter/material.dart';
import 'package:back_office_tribuneo_v2/domain/models/qrcode_format_model.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/common.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/arc/arc.dart';

/// Choix du format à la génération des chèques d'une commande (spec BO du
/// 01/12/2026) : un bouton pleine largeur par format reçu de l'API, dans
/// l'ordre reçu, aucun présélectionné. Retourne le `code` choisi, ou `null`
/// sur « Annuler » ou fermeture.
class QrCodeFormatDialog extends StatelessWidget {
  final String orderNumber;
  final List<QrCodeFormatModel> formats;

  const QrCodeFormatDialog(
      {super.key, required this.orderNumber, required this.formats});

  static Future<String?> show(BuildContext context,
      {required String orderNumber,
      required List<QrCodeFormatModel> formats}) {
    return showDialog<String>(
      context: context,
      builder: (_) =>
          QrCodeFormatDialog(orderNumber: orderNumber, formats: formats),
    );
  }

  /// Ligne d'aide sous le libellé de l'API ; aucune pour un code inconnu.
  /// Pas de « recto-verso » pour le format chèque : VDPC est en recto seul.
  static String? helpFor(String code) => switch (code) {
        QrCodeFormatModel.a4 => 'Un PDF par chèque, à imprimer et plier en deux.',
        QrCodeFormatModel.cheque =>
          '3 chèques par page A4, à découper. Économise le papier.',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    return ArcDialog(
      icon: Icons.qr_code_2_rounded,
      title: 'Format des chèques — commande $orderNumber',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final QrCodeFormatModel format in formats) ...[
            const SizedBox(height: 10),
            _FormatButton(
              key: ValueKey('qrcode-format-${format.code}'),
              format: format,
              onPressed: () => Navigator.of(context).pop(format.code),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
      ],
    );
  }
}

class _FormatButton extends StatelessWidget {
  final QrCodeFormatModel format;
  final VoidCallback onPressed;

  const _FormatButton(
      {super.key, required this.format, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final String? help = QrCodeFormatDialog.helpFor(format.code);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        foregroundColor: kNavy900,
        backgroundColor: kSurface,
        side: const BorderSide(color: kBorderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(format.label.isEmpty ? format.code : format.label,
              style: ArcText.cardTitle()),
          if (help != null) ...[
            const SizedBox(height: 2),
            Text(help, style: ArcText.small()),
          ],
        ],
      ),
    );
  }
}
