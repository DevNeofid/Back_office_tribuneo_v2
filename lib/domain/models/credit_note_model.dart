import 'dart:math' as math;

/// Les montants des pièces comptables ont deux décimales dans le contrat API.
int euroCents(Object? euros) => (num.parse(euros.toString()) * 100).round();

class OrderCreditSummary {
  final int count;
  final int total;
  final int? net;
  final int refund;

  OrderCreditSummary.fromJson(Map<String, dynamic> json)
      : count = json['count'] as int,
        total = euroCents(json['total_amount']),
        net = json['net_amount'] == null ? null : euroCents(json['net_amount']),
        refund = euroCents(json['amount_to_refund']);

  Map<String, dynamic> toJson() => {
        'count': count,
        'total_amount': total / 100,
        'net_amount': net == null ? null : net! / 100,
        'amount_to_refund': refund / 100,
      };
}

class CreditVoucher {
  final int id;
  final int amount;
  final String? beneficiary;
  final String? expiry;
  final bool cancellable;
  final String? reason;

  CreditVoucher.fromJson(Map<String, dynamic> json)
      : id = json['id_qrcode'] as int,
        amount = euroCents(json['amount']),
        beneficiary = json['beneficiary'] as String?,
        expiry = json['expiry_date'] as String?,
        cancellable = json['cancellable'] == true,
        reason = json['reason'] as String?;

  String get stateLabel => cancellable
      ? 'Annulable'
      : switch (reason) {
          'CANCELLED' => 'Déjà annulé',
          'SCANNED' => 'Scanné',
          'EXPIRED' => 'Expiré',
          'SPENT' => 'Dépensé',
          _ => 'Non éligible',
        };
}

List<CreditVoucher> _vouchers(Map<String, dynamic> json) =>
    (json['vouchers'] as List)
        .cast<Map<String, dynamic>>()
        .map(CreditVoucher.fromJson)
        .toList();

class CreditEligibility {
  final String orderNumber, invoiceNumber, invoiceDate;
  final int invoiced, credited, paid, due, cancellableAmount, cancellableCount;
  final List<CreditVoucher> vouchers;

  CreditEligibility.fromJson(Map<String, dynamic> json)
      : orderNumber = json['order_number'] as String,
        invoiceNumber = json['invoice']['invoice_number'] as String,
        invoiceDate = json['invoice']['created_date'] as String,
        invoiced = euroCents(json['invoice']['total_amount']),
        credited = euroCents(json['credited_amount']),
        paid = euroCents(json['paid_amount']),
        due = euroCents(json['due_amount']),
        cancellableCount = json['cancellable_count'] as int,
        cancellableAmount = euroCents(json['cancellable_amount']),
        vouchers = _vouchers(json);

  CreditPreview preview(Set<int> selection, {required bool full}) {
    final amount = full
        ? cancellableAmount
        : vouchers
            .where((v) => v.cancellable && selection.contains(v.id))
            .fold<int>(0, (sum, v) => sum + v.amount);
    final deducted = math.min(amount, due);
    return CreditPreview(amount, deducted, amount - deducted, due - deducted,
        invoiced - credited - amount);
  }
}

class CreditPreview {
  final int amount, deducted, refund, dueAfter, netAfter;
  const CreditPreview(
      this.amount, this.deducted, this.refund, this.dueAfter, this.netAfter);
}

/// Champs communs à la liste et à la pièce retournée par la création ou le détail.
class CreditNote {
  final int id;
  final String number, date, invoiceNumber, customer;
  final int total, deducted, refund;

  CreditNote.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        number = json['credit_note_number'] as String,
        date = json['created_date'] as String,
        invoiceNumber = (json['invoice_number'] ??
            json['invoice']['invoice_number']) as String,
        customer = (json['entity_name'] ?? json['customer']['name']) as String,
        total = euroCents(json['total_amount']),
        deducted = euroCents(json['amount_deducted']),
        refund = euroCents(json['amount_to_refund']);
}

class CreditNoteDetail extends CreditNote {
  final String invoiceDate, orderNumber, reason;
  final bool full;
  final List<CreditVoucher> vouchers;

  CreditNoteDetail.fromJson(Map<String, dynamic> json)
      : invoiceDate = json['invoice']['created_date'] as String,
        orderNumber = json['order_number'] as String,
        reason = json['reason'] as String,
        full = json['is_full'] == true || json['is_full'] == 1,
        vouchers = _vouchers(json),
        super.fromJson(json);
}
