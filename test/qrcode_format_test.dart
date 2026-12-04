import 'package:back_office_tribuneo_v2/domain/models/qrcode_format_model.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/arc/arc.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/qrcode_format_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

// Format chèque à la génération des chèques cadeaux (spec BO du 01/12/2026).

const List<QrCodeFormatModel> _twoFormats = [
  QrCodeFormatModel(code: 'a4', label: 'Format A4 (dépliant plié en deux)'),
  QrCodeFormatModel(code: 'cheque', label: 'Format chèque (3 par page A4)'),
];

/// Ouvre le dialogue depuis un bouton et range le code renvoyé dans [result].
Future<void> _pumpLauncher(WidgetTester tester, List<String?> result,
    {List<QrCodeFormatModel> formats = _twoFormats}) async {
  tester.view.physicalSize = const Size(900, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: ArcTheme.light(),
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result.add(await QrCodeFormatDialog.show(
              context,
              orderNumber: 'C202612011',
              formats: formats)),
          child: const Text('Ouvrir'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('QrCodeFormatModel', () {
    test('fromJson lit code et libellé', () {
      final f = QrCodeFormatModel.fromJson(
          {'code': 'cheque', 'label': 'Format chèque (3 par page A4)'});
      expect(f.code, QrCodeFormatModel.cheque);
      expect(f.label, 'Format chèque (3 par page A4)');
    });

    test('fromJson : champs manquants → chaînes vides', () {
      final f = QrCodeFormatModel.fromJson({});
      expect(f.code, '');
      expect(f.label, '');
    });

    test('réponse de l\'API : formats dans l\'ordre reçu', () {
      final formats = QrCodeFormatModel.listFromResponseData({
        'default': 'a4',
        'formats': [
          {'code': 'a4', 'label': 'Format A4 (dépliant plié en deux)'},
          {'code': 'cheque', 'label': 'Format chèque (3 par page A4)'},
        ],
      });
      expect(formats!.map((f) => f.code), ['a4', 'cheque']);
    });

    test('le format par défaut est remonté en tête', () {
      final formats = QrCodeFormatModel.listFromResponseData({
        'default': 'a4',
        'formats': [
          {'code': 'cheque', 'label': 'Chèque'},
          {'code': 'a4', 'label': 'A4'},
        ],
      });
      expect(formats!.map((f) => f.code), ['a4', 'cheque']);
    });

    test('INDEPS : A4 seul', () {
      final formats = QrCodeFormatModel.listFromResponseData({
        'default': 'a4',
        'formats': [
          {'code': 'a4', 'label': 'Format A4 (dépliant plié en deux)'},
        ],
      });
      expect(formats!.single.code, 'a4');
    });

    test('réponse inexploitable ou vide → null (repli A4 du dépôt)', () {
      expect(QrCodeFormatModel.listFromResponseData(null), isNull);
      expect(QrCodeFormatModel.listFromResponseData('erreur'), isNull);
      expect(QrCodeFormatModel.listFromResponseData({'default': 'a4'}), isNull);
      expect(
          QrCodeFormatModel.listFromResponseData({'formats': []}), isNull);
      expect(
          QrCodeFormatModel.listFromResponseData({
            'formats': [
              {'label': 'sans code'}
            ]
          }),
          isNull);
    });

    test('repli : A4 seul', () {
      expect(QrCodeFormatModel.fallback.single.code, QrCodeFormatModel.a4);
    });
  });

  group('QrCodeFormatDialog', () {
    testWidgets('titre, 2 boutons dans l\'ordre reçu avec leur aide',
        (tester) async {
      await _pumpLauncher(tester, []);

      expect(find.text('Format des chèques — commande C202612011'),
          findsOneWidget);
      final Offset a4 =
          tester.getTopLeft(find.byKey(const ValueKey('qrcode-format-a4')));
      final Offset cheque =
          tester.getTopLeft(find.byKey(const ValueKey('qrcode-format-cheque')));
      expect(a4.dy, lessThan(cheque.dy));
      expect(find.text('Un PDF par chèque, à imprimer et plier en deux.'),
          findsOneWidget);
      expect(find.text('3 chèques par page A4, à découper. Économise le papier.'),
          findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    });

    testWidgets('l\'ordre suit la liste reçue', (tester) async {
      await _pumpLauncher(tester, [],
          formats: _twoFormats.reversed.toList());
      final Offset a4 =
          tester.getTopLeft(find.byKey(const ValueKey('qrcode-format-a4')));
      final Offset cheque =
          tester.getTopLeft(find.byKey(const ValueKey('qrcode-format-cheque')));
      expect(cheque.dy, lessThan(a4.dy));
    });

    testWidgets('un tap renvoie le code du format', (tester) async {
      final List<String?> result = [];
      await _pumpLauncher(tester, result);
      await tester.tap(find.text('Format chèque (3 par page A4)'));
      await tester.pumpAndSettle();
      expect(result, ['cheque']);
      expect(find.byType(QrCodeFormatDialog), findsNothing);
    });

    testWidgets('« Annuler » renvoie null', (tester) async {
      final List<String?> result = [];
      await _pumpLauncher(tester, result);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(result, [null]);
    });

    testWidgets('format inconnu : libellé de l\'API, sans ligne d\'aide',
        (tester) async {
      await _pumpLauncher(tester, [], formats: const [
        QrCodeFormatModel(code: 'a4', label: 'A4'),
        QrCodeFormatModel(code: 'carte', label: 'Format carte'),
      ]);
      expect(find.text('Format carte'), findsOneWidget);
      expect(QrCodeFormatDialog.helpFor('carte'), isNull);
    });
  });
}
