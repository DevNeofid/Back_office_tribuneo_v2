import 'package:flutter/material.dart';

import '../../../data/local/storage_function.dart';
import '../../../domain/models/credit_note_model.dart';
import '../../../domain/models/order_model.dart';
import '../../../domain/repositories/credit_note_repository.dart';
import '../../utils/invoice_download.dart';
import '../arc/arc.dart';
import 'credit_note_history.dart';
import 'issue_credit_note.dart';
import 'order_sheet.dart';

class OrderBilling extends StatefulWidget {
  final OrderModel order;
  final CreditNoteRepository? service;
  final Future<void> Function() refreshOrder;
  final VoidCallback onOrderChanged;
  const OrderBilling(
      {super.key,
      required this.order,
      this.service,
      required this.refreshOrder,
      required this.onOrderChanged});
  @override
  State<OrderBilling> createState() => _OrderBillingState();
}

class _OrderBillingState extends State<OrderBilling> {
  late Future<CreditEligibility>? eligibility =
      widget.service?.isCurrent == true
          ? widget.service!.eligibility(widget.order.id!)
          : null;
  int revision = 0;
  bool disabled = false;

  Future<void> _open() async {
    final service = widget.service!;
    if (!service.isCurrent) return;
    final result = await showOrderSessionDialog<CreditIssueResult>(
        context,
        (_) => IssueCreditNote(
            onDownload: downloadCreditPdf,
            orderId: widget.order.id!,
            service: service,
            refreshSummary: widget.refreshOrder));
    if (!mounted || !service.isCurrent) return;
    if (result == CreditIssueResult.orderChanged) {
      widget.onOrderChanged();
      return;
    }
    setState(() {
      disabled = disabled || result == CreditIssueResult.disabled;
      revision++;
      eligibility = service.eligibility(widget.order.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service?.isCurrent == true ? widget.service : null;
    final summary = widget.order.creditNotes;
    final epoch = StorageFunction.sessionEpoch.value;
    return FutureBuilder<CreditEligibility>(
        future: eligibility,
        builder: (context, snapshot) {
          final data = snapshot.data;
          final net = summary?.net;
          final gross = net != null ? net + summary!.total : data?.invoiced;
          final pending = service?.pending.containsKey(widget.order.id) == true;
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArcSectionTitle('Facturation',
                    count: summary == null
                        ? null
                        : '${summary.count} avoir${summary.count > 1 ? 's' : ''}'),
                Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                        icon: const Icon(Icons.download_outlined),
                        label: Text(data == null
                            ? 'Télécharger la facture'
                            : 'Facture ${data.invoiceNumber}'),
                        onPressed: () => downloadOrderInvoice(
                            context, widget.order.id!,
                            fallbackName: 'Facture_${widget.order.orderNumber}',
                            tenant: service?.tenant,
                            dismissOn: StorageFunction.sessionEpoch,
                            isCurrent: () =>
                                mounted &&
                                epoch == StorageFunction.sessionEpoch.value &&
                                !StorageFunction.sessionChanging))),
                if (gross != null)
                  Text([
                    'Facturé ${creditMoney(gross)}',
                    if (summary != null)
                      'Avoirs −${creditMoney(summary.total)}',
                    if (net != null) 'Net facturé ${creditMoney(net)}',
                  ].join(' · ')),
                if (summary != null && summary.refund > 0)
                  OrderNotice(refundNotice(summary.refund)),
                CreditNoteHistory(
                    onDownload: downloadCreditPdf,
                    key: ValueKey(revision),
                    service: service,
                    orderId: widget.order.id),
                if (service?.canIssue == true && !disabled) ...[
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(),
                  if (snapshot.hasError)
                    TextButton(
                        onPressed: () => setState(() => eligibility =
                            service!.eligibility(widget.order.id!)),
                        child: const Text(
                            'Impossible de vérifier les chèques · Réessayer')),
                  if (data?.cancellableCount == 0)
                    const Text(
                        'Tous les chèques de cette commande sont déjà annulés, scannés, dépensés ou expirés, ou ne sont pas éligibles.'),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                          onPressed: pending ||
                                  (snapshot.connectionState ==
                                          ConnectionState.done &&
                                      (data?.cancellableCount ?? 0) > 0)
                              ? _open
                              : null,
                          child: Text(pending
                              ? 'Reprendre l’émission'
                              : 'Émettre un avoir'))),
                ],
              ]);
        });
  }
}
