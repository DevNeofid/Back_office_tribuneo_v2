import 'package:back_office_tribuneo_v2/domain/models/credit_note_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/order_model.dart';
import 'package:back_office_tribuneo_v2/domain/repositories/credit_note_repository.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/payment_submission_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CreditEligibility eligibility(
          {required num due,
          required List<num> amounts,
          num total = 1000,
          num credited = 0}) =>
      CreditEligibility.fromJson({
        'order_number': 'C1',
        'invoice': {
          'invoice_number': 'FATN1',
          'created_date': '2026-12-01',
          'total_amount': total
        },
        'credited_amount': credited,
        'due_amount': due,
        'paid_amount': 400,
        'cancellable_count': amounts.length,
        'cancellable_amount':
            amounts.fold<num>(0, (a, b) => a + b).toStringAsFixed(2),
        'vouchers': [
          for (var i = 0; i < amounts.length; i++)
            {'id_qrcode': i, 'amount': amounts[i], 'cancellable': true},
          {
            'id_qrcode': 99,
            'amount': 20,
            'cancellable': false,
            'reason': 'SCANNED'
          },
        ],
      });

  test('3 chèques à 33,33 et une ligne scannée', () {
    final data = eligibility(due: 200, amounts: [33.33, 33.33, 33.33]);
    expect(data.preview({0, 1, 2, 99}, full: false).amount, 9999);
    expect(data.preview({}, full: false).amount, 0);
    expect(data.vouchers.last.stateLabel, 'Scanné');
  });

  test('la part déjà payée est remboursée hors Tribuneo', () {
    final data = eligibility(due: 600, amounts: [800]);
    final p = data.preview({0}, full: false);
    expect([p.deducted, p.refund, p.dueAfter, p.netAfter],
        [60000, 20000, 0, 20000]);
  });

  test('un avoir total peut laisser un net positif', () {
    final data =
        eligibility(due: 0, total: 200, credited: 100, amounts: [20, 20, 20]);
    final p = data.preview({0, 1, 2}, full: true);
    expect([p.amount, p.deducted, p.refund, p.dueAfter, p.netAfter],
        [6000, 0, 6000, 0, 4000]);
  });

  test('le solde après avoir plafonne le paiement au centime', () {
    final p = eligibility(due: 600, amounts: [300]).preview({0}, full: false);
    final sent = <double>[];
    PaymentSubmissionRefusal? pay(String amount) => submitPaymentIfAcceptable(
        hasPaymentMethod: true,
        sumOfPayments: 400,
        orderTotal: 1000,
        dueCents: p.dueAfter,
        amountText: amount,
        send: sent.add);
    expect(pay('300,01'), PaymentSubmissionRefusal.exceedsOrderTotal);
    expect(pay('300,00'), isNull);
    expect(sent, [300]);
  });

  test('les deux formes de création sont exclusives, la sélection est figée',
      () {
    final ids = {3, 5};
    final partial = CreditNoteRequest(
        orderId: 1, reason: 'Retour', full: false, key: 'k', ids: ids);
    ids.clear();
    expect(partial.toJson(), {
      'id_order': 1,
      'reason': 'Retour',
      'qrcode_ids': [3, 5]
    });
    final full = CreditNoteRequest(
        orderId: 1, reason: 'Retour', full: true, key: 'j', ids: [3, 5]);
    expect(full.toJson(), {'id_order': 1, 'reason': 'Retour', 'full': true});
  });

  test('anciennes commandes, commande sans facture et net nul sont distincts',
      () {
    expect(OrderModel.fromJson({}).creditNotes, isNull);
    final summary = {
      'count': 0,
      'total_amount': 0,
      'amount_to_refund': 0,
      'net_amount': null
    };
    expect(OrderModel.fromJson({'credit_notes': summary}).hasInvoice, isFalse);
    expect(
        OrderModel.fromJson({
          'credit_notes': {...summary, 'net_amount': '0.00'}
        }).hasInvoice,
        isTrue);
  });
}
