import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/idempotency_key.dart';
import '../../../domain/errors/api_exception.dart';
import '../../../domain/models/credit_note_model.dart';
import '../../../domain/repositories/credit_note_repository.dart';
import '../../utils/formatters.dart';
import 'credit_note_history.dart';
import 'order_sheet.dart';

enum CreditIssueResult { issued, disabled, orderChanged }

class IssueCreditNote extends StatefulWidget {
  final int orderId;
  final CreditNoteRepository service;
  final CreditPdfDownload onDownload;
  final VoidCallback refreshSummary;
  const IssueCreditNote(
      {super.key,
      required this.orderId,
      required this.onDownload,
      required this.service,
      required this.refreshSummary});
  @override
  State<IssueCreditNote> createState() => _IssueCreditNoteState();
}

class _IssueCreditNoteState extends State<IssueCreditNote> {
  final reason = TextEditingController();
  final reasonFocus = FocusNode();
  final selected = <int>{};
  String key = generateIdempotencyKey();
  CreditEligibility? eligibility;
  CreditNoteDetail? issued;
  String? message;
  bool full = false, confirming = false, busy = false, loadFailed = false;
  CreditNoteRequest? get pending => widget.service.pending[widget.orderId];
  bool get current => mounted && widget.service.isCurrent;

  @override
  void initState() {
    super.initState();
    if (pending == null) _reload();
  }

  @override
  void dispose() {
    reason.dispose();
    reasonFocus.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    if (!current) return;
    setState(() {
      busy = true;
      loadFailed = false;
      confirming = false;
    });
    try {
      final data = await widget.service.eligibility(widget.orderId);
      if (!current) return;
      setState(() {
        selected.retainAll(
            data.vouchers.where((v) => v.cancellable).map((v) => v.id));
        full = false;
        eligibility = data;
      });
    } catch (e) {
      if (!current) return;
      if (_handleExit(e)) return;
      setState(() => loadFailed = true);
    } finally {
      if (current) setState(() => busy = false);
    }
  }

  bool _handleExit(Object e) {
    if (e is! ApiException) return false;
    final disabled = e.code == 'CREDIT_NOTES_DISABLED';
    if (!disabled &&
        e.code != 'ORDER_NOT_INVOICED' &&
        e.code != 'ORDER_NOT_FOUND') return false;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(disabled
            ? 'L’émission des avoirs est désactivée sur ce réseau.'
            : 'La situation de cette commande a changé. La liste va être actualisée.')));
    Navigator.pop(context,
        disabled ? CreditIssueResult.disabled : CreditIssueResult.orderChanged);
    return true;
  }

  Future<void> _submit() async {
    if (busy || !current || !widget.service.canIssue) return;
    final request = pending ??
        CreditNoteRequest(
            orderId: widget.orderId,
            reason: reason.text.trim(),
            key: key,
            full: full,
            ids: selected);
    widget.service.pending[widget.orderId] = request;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final note = await widget.service.issue(request);
      if (!current) return;
      widget.service.pending.remove(widget.orderId);
      setState(() => issued = note);
      widget.refreshSummary();
    } catch (e) {
      if (!current) return;
      final code = e is ApiException ? e.code : null;
      if (code == null ||
          [
            'SERVER_ERROR',
            'IDEMPOTENCY_REQUEST_IN_PROGRESS',
            'IDEMPOTENCY_KEY_RETRY'
          ].contains(code)) {
        setState(() => message = 'L’issue de l’envoi est inconnue.');
        return;
      }
      widget.service.pending.remove(widget.orderId);
      if (_handleExit(e)) return;
      // Une reprise après réouverture restaure aussi le brouillon en cas de refus.
      selected
        ..clear()
        ..addAll(request.ids);
      reason.text = request.reason;
      full = request.full;
      key = generateIdempotencyKey();
      final details = (e as ApiException).details;
      final changed = details['qrcode_ids'] ?? details['vouchers'];
      final ids = changed is List
          ? changed
              .map((v) => v is Map ? v['id_qrcode'] : v)
              .whereType<int>()
              .join(', ')
          : '';
      final reasonError =
          code == 'REASON_REQUIRED' || code == 'REASON_TOO_LONG';
      setState(() {
        confirming = false;
        message = switch (code) {
          'VOUCHER_STATE_CHANGED' ||
          'VOUCHER_NOT_CANCELLABLE' =>
            'La sélection a changé${ids.isEmpty ? '' : ' (chèques $ids)'}. Vérifiez les quantités et les montants.',
          'CREDIT_NOTE_EMPTY' => 'Sélectionnez au moins un chèque.',
          'REASON_REQUIRED' ||
          'REASON_TOO_LONG' =>
            'Saisissez un motif de 1 à 255 caractères.',
          'CREDIT_EXCEEDS_INVOICE' =>
            'Le cumul des avoirs dépasserait le montant facturé.',
          'NUMBERING_BUSY' =>
            'L’émission est temporairement occupée. Vous pouvez réessayer.',
          _ => e.message,
        };
      });
      if (code == 'CREDIT_EXCEEDS_INVOICE') widget.refreshSummary();
      if (eligibility == null ||
          [
            'VOUCHER_STATE_CHANGED',
            'VOUCHER_NOT_CANCELLABLE',
            'CREDIT_EXCEEDS_INVOICE',
            'CREDIT_NOTE_EMPTY'
          ].contains(code)) {
        await _reload();
      }
      if (reasonError && current) reasonFocus.requestFocus();
    } finally {
      if (current) setState(() => busy = false);
    }
  }

  void _selectAll(bool total) => setState(() {
        selected
          ..clear()
          ..addAll(eligibility!.vouchers
              .where((v) => v.cancellable)
              .map((v) => v.id));
        full = total;
      });

  @override
  Widget build(BuildContext context) {
    final data = eligibility;
    final receipt = issued;
    final uncertain = pending != null && !busy;
    final preview = data?.preview(selected, full: full);
    final count = full ? data?.cancellableCount ?? 0 : selected.length;
    final validReason =
        reason.text.trim().isNotEmpty && reason.text.characters.length <= 255;
    final editing =
        receipt == null && !uncertain && !busy && !loadFailed && data != null;
    return PopScope(
        canPop: !busy,
        child: OrderSheet(
          width: 800,
          semanticLabel: 'Émettre un avoir',
          header: OrderSheetHeader(
              title: receipt == null
                  ? 'Émettre un avoir'
                  : 'Avoir ${receipt.number}',
              eyebrow: data == null
                  ? null
                  : OrderSheetEyebrow('Commande ${data.orderNumber}',
                      data: true)),
          body:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (message != null) OrderNotice(message!, warning: true),
            if (busy)
              const LinearProgressIndicator()
            else if (receipt != null)
              CreditNoteReceipt(note: receipt)
            else if (uncertain) ...[
              const Text(
                  'Vérifiez l’historique avant toute nouvelle émission. Réessayer reprend exactement le même envoi.'),
              CreditNoteHistory(
                  onDownload: widget.onDownload,
                  service: widget.service,
                  orderId: widget.orderId),
            ] else if (loadFailed)
              TextButton(
                  onPressed: _reload,
                  child: const Text(
                      'Impossible de vérifier les chèques · Réessayer'))
            else if (data != null && preview != null) ...[
              Text(
                  'Facture ${data.invoiceNumber} du ${formatFrenchDate(data.invoiceDate)}'),
              Text(
                  'Facturé ${creditMoney(data.invoiced)} · Déjà crédité ${creditMoney(data.credited)}'),
              Text(
                  'Déjà payé ${creditMoney(data.paid)} · Reste dû ${creditMoney(data.due)}'),
              const Divider(),
              if (!confirming) ...[
                Wrap(spacing: 12, children: [
                  OutlinedButton(
                      onPressed: () => _selectAll(false),
                      child: const Text('Tout cocher')),
                  OutlinedButton(
                      onPressed: () => _selectAll(true),
                      child: const Text('Avoir total')),
                ]),
                for (final v in data.vouchers)
                  CheckboxListTile(
                    value: selected.contains(v.id),
                    title: Text('Chèque n° ${v.id} · ${creditMoney(v.amount)}'),
                    subtitle: Text(
                        '${v.beneficiary ?? '—'} · ${formatFrenchDate(v.expiry)} · ${v.stateLabel}'),
                    onChanged: !v.cancellable
                        ? null
                        : (checked) => setState(() {
                              full = false;
                              if (checked == true) {
                                selected.add(v.id);
                              } else {
                                selected.remove(v.id);
                              }
                            }),
                  ),
                TextField(
                    controller: reason,
                    focusNode: reasonFocus,
                    maxLength: 255,
                    maxLengthEnforcement: MaxLengthEnforcement.none,
                    decoration: InputDecoration(
                        labelText: 'Motif obligatoire',
                        errorText: reason.text.isNotEmpty && !validReason
                            ? 'Saisissez un motif de 1 à 255 caractères.'
                            : null),
                    onChanged: (_) => setState(() {})),
              ] else
                SelectableText('Motif · ${reason.text.trim()}'),
              const Divider(),
              Text(
                  '${full ? 'Avoir total' : 'Sélection partielle'} · ${plural(count, 'chèque')} · ${creditMoney(preview.amount)}'),
              Text(
                  'Déduit du reste dû sur cette facture · ${creditMoney(preview.deducted)}'),
              Text(
                  'À rembourser par le réseau · ${creditMoney(preview.refund)}'),
              Text(
                  'Reste à encaisser après émission · ${creditMoney(preview.dueAfter)}'),
              Text(
                  'Net facturé après émission · ${creditMoney(preview.netAfter)}'),
              if (confirming)
                OrderNotice(
                    'Un avoir est définitif. Les $count chèques sélectionnés seront annulés et ne pourront plus être utilisés.'
                    '${preview.refund > 0 ? ' ${creditMoney(preview.refund)} seront à rembourser au client par vos soins, hors Tribuneo.' : ''}',
                    warning: true),
            ],
          ]),
          footer: OrderSheetFooter(actions: [
            OutlinedButton(
                onPressed: busy
                    ? null
                    : () {
                        if (editing && confirming) {
                          setState(() => confirming = false);
                        } else {
                          Navigator.pop(
                              context,
                              receipt == null
                                  ? null
                                  : CreditIssueResult.issued);
                        }
                      },
                child: Text(editing && confirming
                    ? 'Revenir à la sélection'
                    : 'Retour à la commande')),
            if (receipt != null)
              FilledButton(
                  onPressed: () =>
                      widget.onDownload(context, widget.service, receipt),
                  child: const Text('Télécharger le PDF'))
            else if (uncertain)
              FilledButton(onPressed: _submit, child: const Text('Réessayer'))
            else if (editing)
              FilledButton(
                  onPressed: count == 0 || !validReason
                      ? null
                      : confirming
                          ? _submit
                          : () => setState(() => confirming = true),
                  child: Text(confirming
                      ? 'Confirmer l’émission'
                      : 'Vérifier l’avoir')),
          ]),
        ));
  }
}
