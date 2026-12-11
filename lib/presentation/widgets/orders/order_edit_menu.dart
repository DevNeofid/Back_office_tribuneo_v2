import 'package:flutter/material.dart';
import '../../../domain/models/order_model.dart';

const invoicedDeleteNotice =
    'Cette commande est facturée. Pour annuler des chèques, passez par un avoir.';

/// Les anciennes réponses de la liste n'incluent pas le statut de facturation.
/// Dans ce cas, on le lit uniquement à l’ouverture du menu de cette commande.
class OrderEditMenu extends StatefulWidget {
  final OrderModel order;
  final Future<bool> Function() readInvoiced;
  final VoidCallback edit, expiry, merchants, delete;
  const OrderEditMenu(
      {super.key,
      required this.order,
      required this.readInvoiced,
      required this.edit,
      required this.expiry,
      required this.merchants,
      required this.delete});
  @override
  State<OrderEditMenu> createState() => _OrderEditMenuState();
}

class _OrderEditMenuState extends State<OrderEditMenu> {
  Future<bool>? status;
  void _read() => setState(() {
        status = widget.order.creditNotes != null
            ? Future.value(widget.order.hasInvoice)
            : widget.readInvoiced();
      });

  @override
  Widget build(BuildContext context) => MenuAnchor(
        onOpen: _read,
        menuChildren: [
          MenuItemButton(onPressed: widget.edit, child: const Text('Modifier')),
          MenuItemButton(
              onPressed: widget.expiry,
              child: const Text('Changer la date de validité')),
          MenuItemButton(
              onPressed: widget.merchants,
              child: const Text('Commerçants acceptés')),
          FutureBuilder<bool>(
              future: status,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done)
                  return const LinearProgressIndicator();
                if (snapshot.hasError)
                  return MenuItemButton(
                      onPressed: _read,
                      child: const Text('Facturation indisponible · Réessayer'),
                      closeOnActivate: false);
                if (snapshot.data == true)
                  return const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 260, child: Text(invoicedDeleteNotice)));
                return MenuItemButton(
                    onPressed: widget.delete, child: const Text('Supprimer'));
              }),
        ],
        builder: (_, controller, __) => IconButton(
            tooltip: 'Édition de la commande',
            icon: const Icon(Icons.more_vert),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open()),
      );
}
