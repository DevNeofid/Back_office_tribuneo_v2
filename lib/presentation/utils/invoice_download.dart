import '../../data/local/storage_function.dart';
import '../../domain/models/credit_note_model.dart';
import '../../domain/repositories/credit_note_repository.dart';
import 'package:flutter/material.dart';

import 'package:back_office_tribuneo_v2/domain/usecases/document_usecase.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/_global.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/file_downloader.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/loading.dart';

/// Télécharge la facture PDF d'une commande, avec la session de l'utilisateur.
///
/// [fallbackName] : nom du fichier si l'API n'en annonce pas.
Future<void> downloadOrderInvoice(BuildContext context, int idOrder,
    {required String fallbackName,
    String? tenant,
    bool Function()? isCurrent,
    Listenable? dismissOn}) async {
  try {
    await LoadingDialog.run(context, 'Génération de la facture...', () async {
      if (isCurrent?.call() == false) return;
      final Map<String, dynamic>? result =
          await DocumentUseCase().downloadFileInvoice(idOrder, tenant: tenant, isCurrent: isCurrent);
      if (isCurrent?.call() == false) return;
      if (result == null) throw Exception('Download failed');
      final List<dynamic> data = result['data'];
      FileDownloader.downloadLargeFile(
          data, result['filename'] ?? fallbackName, 'application/pdf',
          fileExtension: 'pdf');
    }, dismissOn: dismissOn);
  } catch (_) {
    if (isCurrent?.call() == false) return;
    snackbarKey.currentState?.showSnackBar(const SnackBar(
        content: Text('Erreur lors de la génération du fichier.')));
  }
}

Future<void> downloadCreditPdf(
    BuildContext context, CreditNoteRepository service, CreditNote note) async {
  if (!service.isCurrent) return;
  try {
    await LoadingDialog.run(context, 'Téléchargement de l’avoir…', () async {
      final pdf = await service.pdf(note.id);
      if (!service.isCurrent) return;
      final name = pdf.filename?.trim();
      FileDownloader.downloadFile(
          pdf.bytes,
          name == null || name.isEmpty ? 'Avoir_${note.number}.pdf' : name,
          'application/pdf',
          fileExtension: 'pdf');
    }, dismissOn: StorageFunction.sessionEpoch);
  } catch (_) {
    if (context.mounted && service.isCurrent) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Impossible de télécharger le PDF. Vous pouvez réessayer.')));
    }
  }
}
