import 'package:back_office_tribuneo_v2/presentation/utils/local_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('letterKey', () {
    test('ignore les accents et la casse', () {
      expect(letterKey('Ô BISTRO - AURILLAC'), 'O');
      expect(letterKey('élodie'), 'E');
      expect(letterKey('Œuvre'), 'O');
    });

    test('saute la ponctuation de tête', () {
      expect(letterKey("'L'Atelier"), 'L');
      expect(letterKey('« Le Comptoir »'), 'L');
    });

    test('chiffres, noms vides ou sans lettre → #', () {
      expect(letterKey('2 Frères'), '#');
      expect(letterKey(''), '#');
      expect(letterKey(null), '#');
      expect(letterKey('***'), '#');
    });
  });

  test('groupByLetter : A→Z puis #, noms triés sans tenir compte des accents',
      () {
    final groups = groupByLetter<String>(
        ['Orange', '2 Frères', 'Oasis', 'Atelier', 'Ôbistro'], (s) => s);
    expect(groups.keys, ['A', 'O', '#']);
    expect(groups['O'], ['Oasis', 'Ôbistro', 'Orange']);
    expect(groups['#'], ['2 Frères']);
  });
}
