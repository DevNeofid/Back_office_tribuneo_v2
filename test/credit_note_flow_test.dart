import 'dart:typed_data';

import 'package:back_office_tribuneo_v2/domain/errors/api_exception.dart';
import 'package:back_office_tribuneo_v2/domain/models/credit_note_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/paginated_result.dart';
import 'package:back_office_tribuneo_v2/domain/repositories/credit_note_repository.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/credit_note_history.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/issue_credit_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _Repository extends CreditNoteRepository {
  _Repository()
      : super(tenant: 'test', networkAdmin: true, creditNotesEnabled: true);
  final attempts = <CreditNoteRequest>[];
  bool scanned = false;
  @override
  Future<CreditEligibility> eligibility(int orderId) async =>
      CreditEligibility.fromJson({
        'order_number': 'C1',
        'invoice': {
          'invoice_number': 'FATN1',
          'created_date': '2026-12-01',
          'total_amount': 40
        },
        'credited_amount': 0,
        'paid_amount': 40,
        'due_amount': 0,
        'cancellable_count': scanned ? 1 : 2,
        'cancellable_amount': scanned ? 20 : 40,
        'vouchers': [
          {'id_qrcode': 1, 'amount': 20, 'cancellable': true},
          {
            'id_qrcode': 2,
            'amount': 20,
            'cancellable': !scanned,
            'reason': scanned ? 'SCANNED' : null
          },
        ],
      });
  @override
  Future<CreditNoteDetail> issue(CreditNoteRequest request) async {
    attempts.add(request);
    if (attempts.length == 1) {
      scanned = true;
      throw ApiException('Conflit', code: 'VOUCHER_STATE_CHANGED', details: {
        'qrcode_ids': [2]
      });
    }
    if (attempts.length == 2) throw ApiException('Coupure');
    return detail(1);
  }

  @override
  Future<CreditNoteDetail> detail(int id) async => CreditNoteDetail.fromJson({
        'id': id,
        'credit_note_number': 'AVTN00001',
        'created_date': '2026-12-11',
        'invoice': {'invoice_number': 'FATN1', 'created_date': '2026-12-01'},
        'order_number': 'C1',
        'customer': {'name': 'Client'},
        'is_full': false,
        'reason': 'Retour',
        'total_amount': 20,
        'amount_deducted': 0,
        'amount_to_refund': 20,
        'vouchers': [
          {'id_qrcode': 1, 'amount': 20}
        ],
      });
  @override
  Future<PaginatedResult<CreditNote>> list(
          {int? orderId, required int offset, required int limit}) async =>
      const PaginatedResult(items: [], total: 0);
  @override
  Future<({Uint8List bytes, String? filename})> pdf(int id) =>
      throw UnimplementedError();
}

class _HistoryRepository extends _Repository {
  final offsets = <int>[];
  @override
  Future<PaginatedResult<CreditNote>> list(
      {int? orderId, required int offset, required int limit}) async {
    offsets.add(offset);
    if (offsets.length == 1) throw ApiException('Lecture indisponible');
    return PaginatedResult(total: 11, items: [
      for (int i = offset; i < offset + limit && i < 11; i++)
        CreditNote.fromJson({
          'id': i + 1,
          'credit_note_number': 'AVTN${i + 1}',
          'created_date': '2026-12-11',
          'invoice_number': 'FATN1',
          'entity_name': 'Client',
          'total_amount': 20,
          'amount_deducted': 0,
          'amount_to_refund': 20
        }),
    ]);
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  testWidgets('historique indisponible, reprise de lecture et pagination',
      (tester) async {
    final service = _HistoryRepository();
    Widget history(CreditNoteRepository? repository) => MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: CreditNoteHistory(
                    service: repository,
                    onDownload: (context, service, receipt) async {}))));
    await tester.pumpWidget(history(null));
    expect(find.textContaining('pas encore disponible'), findsOneWidget);
    expect(find.text('Aucun avoir émis'), findsNothing);
    await tester.pumpWidget(history(service));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('1–10 sur 11'), findsOneWidget);
    final next = find.byTooltip('Page suivante');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(service.offsets, [0, 0, 10]);
    expect(find.text('AVTN11'), findsOneWidget);
    expect(find.text('11–11 sur 11'), findsOneWidget);
  });

  testWidgets(
      'conflit, nouvelle confirmation, puis reprise exacte après une coupure',
      (tester) async {
    final service = _Repository();
    int refreshed = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: IssueCreditNote(
                orderId: 1,
                onDownload: (context, service, receipt) async {},
                service: service,
                refreshSummary: () => refreshed++))));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final button = find.text(label).first;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tap('Avoir total');
    await tester.enterText(find.byType(TextField), 'Retour');
    await tester.pump();
    await tap('Vérifier l’avoir');
    await tap('Confirmer l’émission');
    expect(service.attempts.single.full, isTrue);
    expect(find.textContaining('La sélection a changé'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Retour');
    await tap('Vérifier l’avoir');
    await tap('Confirmer l’émission');
    expect(service.attempts.last.toJson()['qrcode_ids'], [1]);
    expect(service.attempts.last.key, isNot(service.attempts.first.key));
    expect(find.text('Aucun avoir émis'), findsOneWidget);
    await tap('Réessayer');
    expect(service.attempts[2], same(service.attempts[1]));
    expect(find.text('Avoir AVTN00001'), findsOneWidget);
    expect(refreshed, 1);
    expect(service.pending, isEmpty);
  });
}
