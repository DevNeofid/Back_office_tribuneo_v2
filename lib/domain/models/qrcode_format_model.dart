/// Format de génération des chèques d'une commande, proposé par l'API
/// (`GET qrcode/gen/formats`, spec BO du 01/12/2026).
class QrCodeFormatModel {
  /// Dépliant A4 plié en deux, un PDF par chèque (format historique).
  static const String a4 = 'a4';

  /// 3 chèques par page A4 à découper, un PDF par page.
  static const String cheque = 'cheque';

  /// Repli quand la route des formats échoue : génération A4 directe, comme
  /// avant (le BO ne bloque jamais la génération à cause de cette route).
  static const List<QrCodeFormatModel> fallback = [
    QrCodeFormatModel(code: a4, label: 'Format A4'),
  ];

  /// `a4` | `cheque` ; gardé en `String` pour que de futurs formats ne
  /// cassent rien.
  final String code;

  /// Libellé fourni par l'API.
  final String label;

  const QrCodeFormatModel({required this.code, required this.label});

  factory QrCodeFormatModel.fromJson(Map<String, dynamic> json) =>
      QrCodeFormatModel(
        code: (json['code'] ?? '').toString(),
        label: (json['label'] ?? '').toString(),
      );

  /// Lit le champ `data` de la réponse : formats dans l'ordre reçu, le format
  /// `default` remonté en tête s'il ne l'est pas déjà, entrées sans code
  /// ignorées. `null` si la réponse est inexploitable ou sans format.
  static List<QrCodeFormatModel>? listFromResponseData(dynamic data) {
    if (data is! Map || data['formats'] is! List) return null;
    final List<QrCodeFormatModel> formats = [
      for (final dynamic item in data['formats'] as List)
        if (item is Map)
          QrCodeFormatModel.fromJson(Map<String, dynamic>.from(item)),
    ].where((f) => f.code.isNotEmpty).toList();
    if (formats.isEmpty) return null;

    final String defaultCode = (data['default'] ?? '').toString();
    final int defaultIndex = formats.indexWhere((f) => f.code == defaultCode);
    if (defaultIndex > 0) {
      formats.insert(0, formats.removeAt(defaultIndex));
    }
    return formats;
  }
}
