import 'dart:typed_data';

import 'package:back_office_tribuneo_v2/data/local/storage_function.dart';
import 'package:back_office_tribuneo_v2/domain/models/credit_note_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/paginated_result.dart';

/// Une instance par session du réseau. Le futur adaptateur utilise ce tenant
/// pour toutes les lectures, créations et téléchargements.
abstract class CreditNoteRepository {
  final String tenant;
  final int _epoch = StorageFunction.sessionEpoch.value;
  bool get isCurrent =>
      !StorageFunction.sessionChanging &&
      _epoch == StorageFunction.sessionEpoch.value;
  final bool canIssue;
  CreditNoteRepository(
      {required this.tenant,
      required bool networkAdmin,
      required bool creditNotesEnabled})
      : canIssue = networkAdmin && creditNotesEnabled;

  /// Un envoi sans réponse peut être repris après fermeture de la fiche.
  final pending = <int, CreditNoteRequest>{};

  Future<CreditEligibility> eligibility(int orderId);
  Future<PaginatedResult<CreditNote>> list(
      {int? orderId, required int offset, required int limit});
  Future<CreditNoteDetail> detail(int id);
  Future<CreditNoteDetail> issue(CreditNoteRequest request);
  Future<({Uint8List bytes, String? filename})> pdf(int id);
}

class CreditNoteRequest {
  final int orderId;
  final String reason, key;
  final bool full;
  final List<int> ids;

  CreditNoteRequest(
      {required this.orderId,
      required this.reason,
      required this.key,
      required this.full,
      required Iterable<int> ids})
      : ids = List.unmodifiable(ids);

  Map<String, dynamic> toJson() => {
        'id_order': orderId,
        'reason': reason,
        if (full) 'full': true else 'qrcode_ids': ids,
      };
}
