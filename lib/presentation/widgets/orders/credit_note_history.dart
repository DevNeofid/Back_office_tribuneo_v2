import 'package:flutter/material.dart';

import '../../../data/local/storage_function.dart';
import '../../../domain/errors/api_exception.dart';
import '../../../domain/models/credit_note_model.dart';
import '../../../domain/models/paginated_result.dart';
import '../../../domain/repositories/credit_note_repository.dart';
import '../../utils/formatters.dart';
import '../arc/arc.dart';
import '../loading.dart';

String creditMoney(int cents) => formatEuro(cents / 100);
String refundNotice(int cents) =>
    'À l’émission, ${creditMoney(cents)} déjà réglés par le client étaient à lui rembourser par le réseau, hors Tribuneo.';

/// Ferme précisément la pièce ou la fiche appartenant à la session sortante.
Future<T?> showOrderSessionDialog<T>(
    BuildContext context, WidgetBuilder builder) async {
  if (StorageFunction.sessionChanging) return null;
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<T>(
      context: context, builder: builder, barrierDismissible: false);
  void dismiss() {
    if (route.isActive) navigator.removeRoute(route);
  }

  StorageFunction.sessionEpoch.addListener(dismiss);
  try {
    return await navigator.push(route);
  } finally {
    StorageFunction.sessionEpoch.removeListener(dismiss);
  }
}

typedef CreditPdfDownload = Future<void> Function(
    BuildContext context, CreditNoteRepository service, CreditNote note);

class CreditNoteHistory extends StatefulWidget {
  final CreditNoteRepository? service;
  final int? orderId;
  final CreditPdfDownload onDownload;
  const CreditNoteHistory(
      {super.key, this.service, this.orderId, required this.onDownload});
  @override
  State<CreditNoteHistory> createState() => _CreditNoteHistoryState();
}

class _CreditNoteHistoryState extends State<CreditNoteHistory> {
  static const limit = 10;
  int offset = 0;
  late Future<PaginatedResult<CreditNote>>? page = _read();

  Future<PaginatedResult<CreditNote>>? _read() =>
      widget.service?.isCurrent == true
          ? widget.service!
              .list(orderId: widget.orderId, offset: offset, limit: limit)
          : null;

  void _go(int start) => setState(() {
        offset = start;
        page = _read();
      });

  @override
  void didUpdateWidget(CreditNoteHistory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service ||
        oldWidget.orderId != widget.orderId) {
      offset = 0;
      page = _read();
    }
  }

  Future<void> _open(CreditNote row) async {
    final service = widget.service!;
    if (!service.isCurrent) return;
    try {
      final note = await LoadingDialog.run(
          context, 'Chargement de l’avoir…', () => service.detail(row.id),
          dismissOn: StorageFunction.sessionEpoch);
      if (!mounted || !service.isCurrent) return;
      await showOrderSessionDialog<void>(
          context,
          (context) => ArcDialog(
                title: note.number,
                maxWidth: 680,
                content: CreditNoteReceipt(note: note),
                actions: [
                  OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Fermer')),
                  FilledButton(
                      onPressed: () =>
                          widget.onDownload(context, service, note),
                      child: const Text('Télécharger le PDF')),
                ],
              ));
    } catch (e) {
      if (!mounted || !service.isCurrent) return;
      final missing = e is ApiException && e.code == 'CREDIT_NOTE_NOT_FOUND';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(missing
              ? 'Pièce introuvable.'
              : 'Impossible de charger l’avoir. Réessayez.')));
      if (missing) _go(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.service?.isCurrent != true) {
      return const Padding(
          padding: EdgeInsets.all(16),
          child:
              Text('La consultation des avoirs n’est pas encore disponible.'));
    }
    return FutureBuilder<PaginatedResult<CreditNote>>(
      future: page,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done)
          return const LinearProgressIndicator();
        if (!snapshot.hasData)
          return TextButton(
              onPressed: () => _go(offset),
              child:
                  const Text('Impossible de charger les avoirs · Réessayer'));
        final result = snapshot.requireData;
        if (result.total == 0)
          return const Padding(
              padding: EdgeInsets.all(16), child: Text('Aucun avoir émis'));
        final global = widget.orderId == null;
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      for (final title in [
                        'Avoir',
                        'Date',
                        if (global) ...['Facture', 'Client'],
                        'Montant',
                        'Déduit',
                        'À rembourser',
                        'PDF'
                      ])
                        DataColumn(label: Text(title)),
                    ],
                    rows: [
                      for (final row in result.items)
                        DataRow(cells: [
                          DataCell(TextButton(
                              onPressed: () => _open(row),
                              child: Text(row.number))),
                          DataCell(Text(formatFrenchDate(row.date))),
                          if (global) ...[
                            DataCell(Text(row.invoiceNumber)),
                            DataCell(Text(row.customer))
                          ],
                          for (final value in [
                            row.total,
                            row.deducted,
                            row.refund
                          ])
                            DataCell(Text(creditMoney(value))),
                          DataCell(IconButton(
                              tooltip: 'Télécharger ${row.number}',
                              icon: const Icon(Icons.download_outlined),
                              onPressed: () => widget.onDownload(
                                  context, widget.service!, row))),
                        ])
                    ],
                  )),
              ArcPagination(
                  label:
                      '${offset + 1}–${offset + result.items.length} sur ${result.total}',
                  onPrevious: offset > 0 ? () => _go(offset - limit) : null,
                  onNext: offset + limit < result.total
                      ? () => _go(offset + limit)
                      : null),
            ]);
      },
    );
  }
}

class CreditNoteReceipt extends StatelessWidget {
  final CreditNoteDetail note;
  const CreditNoteReceipt({super.key, required this.note});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${note.customer} · ${formatFrenchDate(note.date)}'),
        Text(
            'Commande ${note.orderNumber} · Facture ${note.invoiceNumber} du ${formatFrenchDate(note.invoiceDate)}'),
        const SizedBox(height: 12),
        Text(note.full ? 'Avoir total' : 'Avoir partiel',
            style: ArcText.sectionTitle()),
        SelectableText(note.reason),
        for (final v in note.vouchers)
          Text('Chèque n° ${v.id} · ${creditMoney(v.amount)}'),
        const Divider(),
        Text('Montant de l’avoir · ${creditMoney(note.total)}'),
        Text(
            'Déduit du reste dû sur cette facture · ${creditMoney(note.deducted)}'),
        if (note.refund > 0) Text(refundNotice(note.refund)),
      ]);
}
