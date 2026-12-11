/// Motif pour lequel la vue Paiements refuse localement une saisie, avant toute
/// confirmation ou requête.
enum PaymentSubmissionRefusal {
  invalidAmount('Saisissez un montant valide, par exemple 12,50 ou 12.50.'),
  amountNotPositive('Le montant doit être supérieur à zéro.'),
  paymentMethodMissing('Choisissez une méthode de paiement.'),
  exceedsOrderTotal(
      'Le montant saisi dépasse le reste à encaisser.');

  const PaymentSubmissionRefusal(this.message);

  final String message;
}

/// Contrôles locaux du montant saisi et de la méthode d'un paiement. [send]
/// n'est appelé que si la saisie est recevable, avec le montant lu ; sinon le
/// motif est renvoyé.
///
/// Le montant doit être lisible, fini et strictement positif (l'API exige
/// `amount > 0`). Il est contrôlé avant la méthode, comme l'était sa lecture.
///
/// Avec un solde actualisé, [dueCents] est le plafond en centimes.
/// Les appels historiques conservent le contrôle sur le total de commande.
PaymentSubmissionRefusal? submitPaymentIfAcceptable({
  required bool hasPaymentMethod,
  required num sumOfPayments,
  required String amountText,
  required num orderTotal,
  int? dueCents,
  required void Function(double amount) send,
}) {
  // Virgule décimale française acceptée. double.tryParse ignore les espaces de
  // bord et refuse deux points : « 1.234,50 » ou « 1,234.50 » ne sont pas lus
  // plutôt que de deviner un séparateur de milliers. Il lit en revanche « NaN »
  // et « Infinity ».
  final double? amount = double.tryParse(amountText.replaceAll(',', '.'));
  if (amount == null || !amount.isFinite) {
    return PaymentSubmissionRefusal.invalidAmount;
  }
  if (amount <= 0) return PaymentSubmissionRefusal.amountNotPositive;
  if (!hasPaymentMethod) return PaymentSubmissionRefusal.paymentMethodMissing;
  if (dueCents == null) {
    if (!(sumOfPayments + amount <= orderTotal)) {
      return PaymentSubmissionRefusal.exceedsOrderTotal;
    }
  } else {
    final scaled = amount * 100;
    if (!scaled.isFinite || scaled.round() > dueCents) {
      return PaymentSubmissionRefusal.exceedsOrderTotal;
    }
    if (scaled.round() / 100 != amount) {
      return PaymentSubmissionRefusal.invalidAmount;
    }
  }
  send(amount);
  return null;
}
