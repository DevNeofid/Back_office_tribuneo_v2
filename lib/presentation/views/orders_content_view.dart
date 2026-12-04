import 'package:back_office_tribuneo_v2/presentation/widgets/tribuneo_loader.dart';
import 'dart:convert';

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:back_office_tribuneo_v2/config/size_config.dart';
import 'package:back_office_tribuneo_v2/core/notifiers/screen_open_requests.dart';
import 'package:back_office_tribuneo_v2/core/utils/idempotency_key.dart';
import 'package:back_office_tribuneo_v2/domain/errors/api_exception.dart';
import 'package:back_office_tribuneo_v2/domain/models/bank_account_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/order_beneficiaries_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/order_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/payment_model.dart';
import 'package:back_office_tribuneo_v2/domain/models/qrcode_format_model.dart';
import 'package:back_office_tribuneo_v2/domain/usecases/bank_account_usecase.dart';
import 'package:back_office_tribuneo_v2/domain/usecases/orders_usecase.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/_global.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/common.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/payment_submission_validation.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/date_formater.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/arc/arc.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/forms/orders/order_form.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/forms/orders/update_order_form.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/loading.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/beneficiaries_dialog.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/order_expiry_date.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/order_restriction_section.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/qrcode_format_dialog.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/show_vouchers.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/orders/order_sheet.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/neo_button.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/file_downloader.dart';

enum SampleItem {
  itemOne,
  itemTwo,
  itemThree,
  itemFour,
  itemFive,
  itemSix,
  itemSeven,
  itemEight
}

enum SampleItem2 { itemOne, itemTwo, itemThree, itemFour }

class OrdersContentView extends StatefulWidget {
  const OrdersContentView({super.key});

  @override
  State<OrdersContentView> createState() => _OrdersContentViewState();
}

class _OrdersContentViewState extends State<OrdersContentView> {
  final TextEditingController _searchController = TextEditingController();
  final OrderUseCase _orderUseCase = OrderUseCase();
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
  late final OrderDataSource _dataSource;
  final PaginatorController _paginator = PaginatorController();
  ScreenOpenRequests? _openRequests;

  @override
  void initState() {
    super.initState();
    _dataSource = OrderDataSource(
      orderUseCase: _orderUseCase,
      onShowPayments: _showPayments,
      onCreateQRCode: _createQRCode,
      onCreateCsv: _createCsv,
      onCreateDeliveryNote: _createDeliveryNote,
      onCreateInvoice: _createInvoice,
      onCreateSummary: _createSummary,
      onShowVouchers: _showVouchers,
      onShowBeneficiaries: _showBeneficiaries,
      onEdit: _editOrder,
      onShowRestriction: (order) => _editOrder(order, focusRestriction: true),
      onChangeExpiryDate: _changeExpiryDate,
      onDelete: _deleteOrder,
    );
    _openRequests = ScreenOpenRequests.maybeOf(context)
      ?..addListener(_handleOpenRequest);
    // Une demande déposée avant l'ouverture de l'écran : on attend la première
    // frame pour pouvoir afficher des dialogues.
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleOpenRequest());
  }

  @override
  void dispose() {
    _openRequests?.removeListener(_handleOpenRequest);
    _paginator.dispose();
    super.dispose();
  }

  /// Deep-link de l'assistant : `order` filtre la liste sur la commande,
  /// `payments` ouvre en plus sa modale de paiement.
  Future<void> _handleOpenRequest() async {
    if (!mounted) return;
    final ScreenOpenRequest? request =
        _openRequests?.take(const {'order', 'payments'});
    final int? idOrder = request?.id;
    if (request == null || idOrder == null) return;

    final OrderModel? order = await LoadingDialog.run(context,
        'Chargement de la commande...', () => _orderUseCase.getOrder(idOrder));
    if (!mounted) return;
    if (order == null) {
      snackbarKey.currentState
          ?.showSnackBar(const SnackBar(content: Text('Élément introuvable')));
      return;
    }
    final String number = order.orderNumber ?? '';
    if (number.isNotEmpty) {
      _searchController.text = number;
      _dataSource.updateSearch(number);
    }
    if (request.screen == 'payments') await _showPayments(order);
  }

  /// Le statut de la commande (facturée, importée, boutique) est lu avant
  /// d'ouvrir le formulaire, pour n'y proposer que ce qui est modifiable.
  Future<void> _editOrder(OrderModel order,
      {bool focusRestriction = false}) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) =>
          const LoadingDialog(loadingText: 'Chargement de la commande...'),
    );
    OrderBeneficiariesModel? status;
    try {
      status = await _orderUseCase.getBeneficiaries(order.id!);
    } catch (_) {
      // Sans statut, le formulaire reste modifiable : l'API refusera ce qui ne
      // l'est pas, avec un message explicite.
      status = null;
    } finally {
      navigatorKey.currentState?.pop();
    }
    if (!mounted) return;

    final bool? changed = await showDialog<bool>(
        useSafeArea: true,
        context: context,
        builder: (context) {
          return UpdateOrderForm(
              orderItem: order,
              orderStatus: status,
              focusRestriction: focusRestriction);
        });
    if (changed == true) {
      _dataSource.refreshDatasource();
    }
  }

  Future<void> _changeExpiryDate(OrderModel order) async {
    final bool updated = await changeOrderExpiryDate(context, order,
        orderUseCase: _orderUseCase);
    if (updated) {
      _dataSource.refreshDatasource();
    }
  }

  Future<void> _showBeneficiaries(OrderModel order) async {
    final bool? saved = await showDialog<bool>(
        useSafeArea: true,
        context: context,
        builder: (context) {
          return BeneficiariesDialog(order: order);
        });
    if (saved == true) {
      _dataSource.refreshDatasource();
    }
  }

  Future<void> _addOrder() async {
    final result = await showDialog(
        useSafeArea: true,
        context: context,
        builder: (context) {
          return const OrderForm(idEntity: -1, entityName: '');
        });
    if (result == true) {
      _dataSource.refreshDatasource();
    }
  }

  /// Formats de génération par tenant, chargés au premier clic (le réseau
  /// peut changer dans le BO sans recréer la vue).
  final Map<String, List<QrCodeFormatModel>> _qrCodeFormatsByTenant = {};

  Future<List<QrCodeFormatModel>> _loadQrCodeFormats() async {
    String? tenant;
    try {
      tenant = await _orderUseCase.getCurrentTenant();
    } catch (_) {}
    final List<QrCodeFormatModel>? cached =
        tenant == null ? null : _qrCodeFormatsByTenant[tenant];
    if (cached != null) return cached;
    if (!mounted) return QrCodeFormatModel.fallback;

    final List<QrCodeFormatModel> formats = await LoadingDialog.run(
        context, 'Chargement…', _orderUseCase.getQrCodeFormats);
    // Le repli A4 n'est pas mis en cache : la route sera réessayée au clic
    // suivant.
    if (tenant != null && !identical(formats, QrCodeFormatModel.fallback)) {
      _qrCodeFormatsByTenant[tenant] = formats;
    }
    return formats;
  }

  /// Un seul format : génération directe. Plusieurs : l'utilisateur choisit à
  /// chaque fois (rien n'est mémorisé) ; « Annuler » ne lance rien.
  Future<void> _createQRCode(OrderModel order) async {
    final List<QrCodeFormatModel> formats = await _loadQrCodeFormats();
    if (!mounted) return;
    String? format = formats.first.code;
    if (formats.length > 1) {
      format = await QrCodeFormatDialog.show(context,
          orderNumber: order.orderNumber ?? '', formats: formats);
      if (format == null || !mounted) return;
    }

    snackbarKey.currentState?.showSnackBar(const SnackBar(
        content: Text(
          'Génération en arrière-plan, vous pouvez continuer à naviguer.',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: kGreen,
        duration: Duration(seconds: 3)));
    _processQRCodeGeneration(order, format);
  }

  Future<void> _processQRCodeGeneration(
      OrderModel order, String format) async {
    try {
      final String name = order.entityName!.replaceAll(' ', '_');
      String? number = order.orderNumber;
      final bool isCheque = format == QrCodeFormatModel.cheque;

      dynamic res =
          await _orderUseCase.createQRCode(order.id!, format: format);

      if (res != null) {
        List<dynamic> listDynamic = res;

        BuildContext? currentContext = navigatorKey.currentState?.context;
        if (currentContext != null) {
          showDialog(
              context: currentContext,
              builder: (BuildContext context) {
                return ArcDialog(
                  icon: Icons.qr_code_2_rounded,
                  tone: ArcTone.success,
                  title: 'Génération terminée',
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Les QR Codes pour la commande $number sont prêts. Le téléchargement commence.'),
                      if (isCheque) ...[
                        const SizedBox(height: 12),
                        const Text(
                            "Impression : taille réelle (100 %). Chaque PDF contient jusqu'à 3 chèques à découper. S'il a 2 pages, imprimez en recto-verso, retournement sur le bord long."),
                      ],
                    ],
                  ),
                  actions: <Widget>[
                    OutlinedButton(
                      child: const Text('Fermer'),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              });
        }

        FileDownloader.downloadLargeFile(
            listDynamic,
            isCheque ? '${name}_${number}_cheques' : '${name}_$number',
            'application/zip',
            fileExtension: 'zip');
      } else {
        snackbarKey.currentState?.showSnackBar(const SnackBar(
            content: Text('Erreur lors de la génération des QRcode.'),
            backgroundColor: kRed));
      }
    } catch (error) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Erreur lors de la génération des QRcode.'),
          backgroundColor: kRed));
    }
  }

  Future<void> _createCsv(OrderModel order) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const LoadingDialog(
            loadingText: 'Téléchargement du fichier CSV...');
      },
    );
    try {
      final String name = order.entityName!.replaceAll(' ', '_');
      String? number = order.orderNumber;

      dynamic res = await _orderUseCase.createCsv(order.id!);
      List<dynamic> listDynamic = res;

      FileDownloader.downloadLargeFile(
          listDynamic, '${name}_$number', 'text/csv',
          fileExtension: 'csv');
    } catch (error) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Erreur lors de la génération du CSV.')));
    } finally {
      navigatorKey.currentState?.pop();
    }
  }

  Future<void> _showVouchers(OrderModel order) async {
    final result = await showDialog(
        useSafeArea: true,
        context: context,
        builder: (context) {
          return ShowVouchers(order: order);
        });

    if (result == true) {
      _dataSource.refreshDatasource();
    }
  }

  Future<void> _showPayments(OrderModel order) async {
    final result = await showDialog(
        useSafeArea: true,
        context: context,
        builder: (context) {
          return ShowPayment(order: order);
        });

    if (result == true) {
      _dataSource.refreshDatasource();
    }
  }

  Future<void> _createInvoice(OrderModel order) async {
    String infos = '';
    try {
      infos = await _orderUseCase.getInvoiceInfos(order.id!);
    } catch (error) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
        content: Text(
            'Erreur : Pensez à vérifier que votre client a une adresse de renseignée ?'),
        backgroundColor: kRed,
      ));
      return;
    }
    String? additionalInfo = await _showAdditionalInfoDialog(infos);
    if (additionalInfo == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    showDialog(
      context: navigatorKey.currentState!.context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const LoadingDialog(loadingText: 'Création de la facture...');
      },
    );

    Map<String, dynamic> invoice = {
      'id_order': order.id,
      'comment': additionalInfo,
      'justDownload': 0,
    };
    try {
      dynamic res = await _orderUseCase.createInvoice(invoice);
      final String name = order.entityName!.replaceAll(' ', '_');
      String? number = order.orderNumber;
      List<dynamic> listDynamic = res;

      FileDownloader.downloadLargeFile(
          listDynamic, 'Facture_${name}_$number', 'application/pdf',
          fileExtension: 'pdf');

      _dataSource.refreshDatasource();
    } catch (error) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
        content: Text(
            'Erreur : Pensez à vérifier que votre client a une adresse de renseignée ?'),
      ));
    } finally {
      navigatorKey.currentState?.pop();
    }
  }

  Future<void> _createSummary(OrderModel order) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const LoadingDialog(
            loadingText: 'Téléchargement du fichier récapitulatif...');
      },
    );
    try {
      final String name = order.entityName!.replaceAll(' ', '_');
      String? number = order.orderNumber;

      dynamic res = await _orderUseCase.createSummary(order.id!);
      List<dynamic> listDynamic = res;

      FileDownloader.downloadLargeFile(
          listDynamic, '${name}_${number}_summary', 'text/csv',
          fileExtension: 'csv');
    } catch (error) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Erreur lors de la génération du récapitulatif.')));
    } finally {
      navigatorKey.currentState?.pop();
    }
  }

  Future<String?> _showAdditionalInfoDialog(String invoiceInfos) async {
    String? additionalInfo;
    TextEditingController textEditingController =
        TextEditingController(text: invoiceInfos);

    bool? dialogResult = await showDialog<bool>(
      context: navigatorKey.currentState!.context,
      builder: (BuildContext context) {
        return ArcDialog(
          icon: Icons.receipt_long_outlined,
          title: 'Voulez-vous ajouter des informations supplémentaires ?',
          maxWidth: 540,
          content: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              controller: textEditingController,
              style: ArcText.body(),
              decoration: const InputDecoration(hintText: 'Référence commande'),
            ),
          ),
          actions: <Widget>[
            OutlinedButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            FilledButton(
              child: const Text('Générer la facture'),
              onPressed: () {
                additionalInfo = textEditingController.text;
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    textEditingController.dispose();

    if (dialogResult == true) {
      return additionalInfo;
    }
    return null;
  }

  Future<void> _createDeliveryNote(OrderModel order) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const LoadingDialog(
            loadingText: 'Génération du bon de livraison...');
      },
    );

    try {
      dynamic res = await _orderUseCase.createDeliveryNote(order.id!);

      final String name = order.entityName!.replaceAll(' ', '_');
      String? number = order.orderNumber;

      List<dynamic> file = res;

      FileDownloader.downloadLargeFile(
          file, 'BL_${name}_$number', 'application/pdf',
          fileExtension: 'pdf');
    } catch (error) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Erreur lors de la génération du PDF.')));
    } finally {
      navigatorKey.currentState?.pop();
    }
  }

  void _deleteOrder(int id) async {
    final result = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return ArcDialog(
            icon: Icons.delete_outline_rounded,
            tone: ArcTone.danger,
            title: 'Supprimer une commande',
            content: const Text(
                'Êtes-vous sûr de vouloir supprimer cette commande ?'),
            actions: <Widget>[
              OutlinedButton(
                child: const Text('Annuler'),
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
              ),
              FilledButton(
                style: arcDangerButtonStyle(),
                child: const Text('Supprimer'),
                onPressed: () async {
                  bool deleted = await _orderUseCase.deleteOrder(id);
                  if (deleted) {
                    Navigator.of(context).pop(true);
                    snackbarKey.currentState?.showSnackBar(const SnackBar(
                        content: Text('Commande supprimée avec succès.'),
                        backgroundColor: kGreen));
                  } else {
                    Navigator.of(context).pop(true);
                    snackbarKey.currentState?.showSnackBar(const SnackBar(
                        content: Text(
                            'Erreur lors de la suppression de la commande, au moins un utilisateur a scanné son bon sur cette commande.'),
                        backgroundColor: kRed));
                  }
                },
              ),
            ],
          );
        });

    if (result == true) {
      _dataSource.refreshDatasource();
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    final bool isCompact = MediaQuery.of(context).size.width < 1500;
    _dataSource.isCompact = isCompact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArcPageHeader(
          eyebrow: 'Réseau',
          title: 'Commandes',
          actions: [
            FilledButton.icon(
              onPressed: () => _addOrder(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter une commande'),
            ),
          ],
        ),
        ValueListenableBuilder<int>(
          valueListenable: _dataSource.currentPageItemCount,
          builder: (context, itemCount, _) {
            final double tableHeight = 44.0 + (itemCount.clamp(1, 50) * 52.0);
            return ArcTableCard(
              toolbar: ArcSearchField(
                controller: _searchController,
                hint: 'Rechercher par numéro de commande, offert par, etc.',
                onChanged: _dataSource.updateSearch,
              ),
              footer: ListenableBuilder(
                listenable: _paginator,
                builder: (context, _) {
                  if (!_paginator.isAttached) {
                    return const ArcPagination(label: '');
                  }
                  final count = _paginator.rowCount;
                  final start = _paginator.currentRowIndex;
                  final end = (start + _paginator.rowsPerPage).clamp(0, count);
                  return ArcPagination(
                    label: count == 0
                        ? 'Aucun résultat'
                        : '${start + 1}–$end sur $count',
                    onPrevious: start > 0 ? _paginator.goToPreviousPage : null,
                    onNext: end < count ? _paginator.goToNextPage : null,
                  );
                },
              ),
              child: SizedBox(
                height: tableHeight,
                child: AsyncPaginatedDataTable2(
                  wrapInCard: false,
                  controller: _paginator,
                  hidePaginator: true,
                  headingRowHeight: 44,
                  dataRowHeight: 52,
                  columnSpacing: isCompact ? 16 : 22,
                  horizontalMargin: isCompact ? 10 : 14,
                  minWidth: isCompact ? 1180 : 1280,
                  rowsPerPage: 50,
                  showCheckboxColumn: false,
                  loading: const Center(
                    child: TribuneoLoader(),
                  ),
                  columns: const [
                    // Largeurs fixes : le n° de commande et les montants ne
                    // doivent jamais passer sur deux lignes.
                    DataColumn2(
                      // Place du cadenas des commandes restreintes.
                      fixedWidth: 152,
                      label: Expanded(
                          child: Center(
                              child: Text('N°', textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      size: ColumnSize.L,
                      label: Expanded(
                          child: Center(
                              child: Text('Offert par',
                                  textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      size: ColumnSize.L,
                      label: Expanded(
                          child: Center(
                              child: Text('Occasion',
                                  textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      size: ColumnSize.S,
                      label: Expanded(
                          child: Center(
                              child: Text('Qté', textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      fixedWidth: 120,
                      numeric: true,
                      label: Text('Payé', maxLines: 1, softWrap: false),
                    ),
                    DataColumn2(
                        fixedWidth: 130,
                        numeric: true,
                        label: Text('Montant total',
                            maxLines: 1, softWrap: false)),
                    DataColumn2(
                      size: ColumnSize.M,
                      label: Text('Paiement'),
                    ),
                    DataColumn2(
                      size: ColumnSize.M,
                      label: Expanded(
                          child: Center(
                              child: Text('Création',
                                  textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      size: ColumnSize.M,
                      label: Expanded(
                          child: Center(
                              child: Text('Expiration',
                                  textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      size: ColumnSize.S,
                      label: Expanded(
                          child: Center(
                              child: Text('Gestion',
                                  textAlign: TextAlign.center))),
                    ),
                    DataColumn2(
                      size: ColumnSize.S,
                      label: Expanded(
                          child: Center(
                              child: Text('Edition',
                                  textAlign: TextAlign.center))),
                    ),
                  ],
                  source: _dataSource,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class OrderDataSource extends AsyncDataTableSource {
  final OrderUseCase _orderUseCase;
  final void Function(OrderModel) onShowPayments;
  final void Function(OrderModel) onCreateQRCode;
  final void Function(OrderModel) onCreateCsv;
  final void Function(OrderModel) onCreateDeliveryNote;
  final void Function(OrderModel) onCreateInvoice;
  final void Function(OrderModel) onCreateSummary;
  final void Function(OrderModel) onShowVouchers;
  final void Function(OrderModel) onShowBeneficiaries;
  final void Function(OrderModel) onEdit;
  final void Function(OrderModel) onShowRestriction;
  final void Function(OrderModel) onChangeExpiryDate;
  final void Function(int) onDelete;
  List<OrderModel> _cachedOrders = [];
  bool _needsReload = true;
  String _searchQuery = '';
  bool isCompact = false;
  final ValueNotifier<int> currentPageItemCount = ValueNotifier<int>(50);

  OrderDataSource({
    required OrderUseCase orderUseCase,
    required this.onShowPayments,
    required this.onCreateQRCode,
    required this.onCreateCsv,
    required this.onCreateDeliveryNote,
    required this.onCreateInvoice,
    required this.onCreateSummary,
    required this.onShowVouchers,
    required this.onShowBeneficiaries,
    required this.onEdit,
    required this.onShowRestriction,
    required this.onChangeExpiryDate,
    required this.onDelete,
  }) : _orderUseCase = orderUseCase;

  void updateSearch(String query) {
    _searchQuery = query;
    super.refreshDatasource();
  }

  @override
  void refreshDatasource() {
    _needsReload = true;
    super.refreshDatasource();
  }

  @override
  Future<AsyncRowsResponse> getRows(int startIndex, int limit) async {
    if (_needsReload) {
      final result = await _orderUseCase.getOrders(limit: 10000, offset: 0);
      _cachedOrders = result.items;
      _needsReload = false;
    }

    final String query = _searchQuery.toLowerCase();
    final List<OrderModel> filtered = query.isEmpty
        ? _cachedOrders
        : _cachedOrders
            .where((o) =>
                (o.orderNumber?.toLowerCase().contains(query) ?? false) ||
                (o.giftFrom?.toLowerCase().contains(query) ?? false) ||
                (o.giftReason?.toLowerCase().contains(query) ?? false) ||
                (o.restriction?.label.toLowerCase().contains(query) ?? false))
            .toList();

    final List<OrderModel> pageItems =
        filtered.skip(startIndex).take(limit).toList();

    final List<DataRow> rows = [];
    for (int i = 0; i < pageItems.length; i++) {
      final order = pageItems[i];
      final int rowIndex = startIndex + i;
      final isEvenRow = rowIndex % 2 == 0;

      final double cellWidth = isCompact ? 120.0 : 170.0;

      rows.add(DataRow(
        color: isEvenRow
            ? WidgetStateProperty.all(kWhite)
            : WidgetStateProperty.all(kSurface2),
        cells: [
          DataCell(Center(
              child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SelectableText(order.orderNumber ?? '',
                    maxLines: 1,
                    style: ArcText.data(color: kNavy900),
                    textAlign: TextAlign.center),
              ),
              // Commande restreinte à une liste de commerçants.
              if (order.restriction != null) ...[
                const SizedBox(width: 4),
                Tooltip(
                  message: restrictionTooltip(order.restriction!),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => onShowRestriction(order),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(Icons.lock_outline_rounded,
                          size: 16, color: kNavy600),
                    ),
                  ),
                ),
              ],
            ],
          ))),
          DataCell(Center(
            child: SizedBox(
              width: cellWidth,
              child: Tooltip(
                message: order.giftFrom ?? '',
                child: Text(
                  order.giftFrom ?? '',
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          )),
          DataCell(Center(
            child: SizedBox(
              width: cellWidth,
              child: Tooltip(
                message: order.orderItems != null
                    ? order.orderItems!.map((e) => e.persoMsg).join(', ')
                    : '',
                child: Text(
                  order.giftReason ?? '',
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          )),
          DataCell(Center(
              child: Text(order.fundQuantity?.toString() ?? '',
                  textAlign: TextAlign.center))),
          DataCell(Align(
              alignment: Alignment.centerRight,
              child: Text(
                (order.paid ?? 0).toStringAsFixed(2),
                maxLines: 1,
                softWrap: false,
                style: ArcText.data(),
              ))),
          DataCell(Align(
              alignment: Alignment.centerRight,
              child: Text(
                (order.totalAmount ?? 0).toStringAsFixed(2),
                maxLines: 1,
                softWrap: false,
                style: ArcText.data(),
              ))),
          DataCell(OrderPaymentStatus.of(order).pill()),
          DataCell(Center(
              child: Text(
                  DateFormater().modifyDate(order.createdDate!.date!) ?? '',
                  textAlign: TextAlign.center))),
          DataCell(Center(
              child: Text(
                  DateFormater().modifyDate(order.fundExpiryDate!.date!) ?? '',
                  textAlign: TextAlign.center,
                  style: ArcText.small(
                      color: isOrderExpired(order) ? kDangerText : kText2)))),
          DataCell(
            Center(
              child: PopupMenuButton<SampleItem>(
                icon: const Icon(Icons.call_to_action_outlined),
                onSelected: (SampleItem item) {
                  if (item == SampleItem.itemOne) {
                    onShowPayments(order);
                  } else if (item == SampleItem.itemTwo) {
                    onCreateQRCode(order);
                  } else if (item == SampleItem.itemThree) {
                    onCreateCsv(order);
                  } else if (item == SampleItem.itemFour) {
                    onCreateDeliveryNote(order);
                  } else if (item == SampleItem.itemFive) {
                    onCreateInvoice(order);
                  } else if (item == SampleItem.itemSix) {
                    onCreateSummary(order);
                  } else if (item == SampleItem.itemSeven) {
                    onShowVouchers(order);
                  } else if (item == SampleItem.itemEight) {
                    onShowBeneficiaries(order);
                  }
                },
                itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<SampleItem>>[
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemOne,
                    child: Text('Paiements'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemTwo,
                    child: Text('Générer les chèques'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemThree,
                    child: Text('Générer le CSV'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemFour,
                    child: Text('Générer le bon de livraison'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemFive,
                    child: Text('Générer la Facture'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemSix,
                    child: Text('Générer le récapitulatif'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemSeven,
                    child: Text('Gestion des bons'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem>(
                    value: SampleItem.itemEight,
                    child: Text('Bénéficiaires (commande importée)'),
                  ),
                ],
              ),
            ),
          ),
          DataCell(
            Center(
              child: PopupMenuButton<SampleItem2>(
                onSelected: (SampleItem2 item) {
                  if (item == SampleItem2.itemOne) {
                    onEdit(order);
                  } else if (item == SampleItem2.itemTwo) {
                    onDelete(order.id!);
                  } else if (item == SampleItem2.itemThree) {
                    onChangeExpiryDate(order);
                  } else if (item == SampleItem2.itemFour) {
                    onShowRestriction(order);
                  }
                },
                itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<SampleItem2>>[
                  const PopupMenuItem<SampleItem2>(
                    value: SampleItem2.itemOne,
                    child: Text('Modifier'),
                  ),
                  const PopupMenuDivider(),
                  // Disponible même après facture.
                  const PopupMenuItem<SampleItem2>(
                    value: SampleItem2.itemThree,
                    child: Text('Changer la date de validité'),
                  ),
                  const PopupMenuDivider(),
                  // Disponible quel que soit l'état de la commande.
                  const PopupMenuItem<SampleItem2>(
                    value: SampleItem2.itemFour,
                    child: Text('Commerçants acceptés'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<SampleItem2>(
                    value: SampleItem2.itemTwo,
                    child: Text('Supprimer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      currentPageItemCount.value = pageItems.length;
    });

    return AsyncRowsResponse(filtered.length, rows);
  }
}

class PaymentMethod {
  final int id;
  final String name;

  PaymentMethod(this.id, this.name);
}

class ShowPayment extends StatefulWidget {
  final OrderModel order;

  const ShowPayment({Key? key, required this.order}) : super(key: key);

  @override
  ShowPaymentState createState() => ShowPaymentState();
}

class ShowPaymentState extends State<ShowPayment> {
  OrderUseCase orderUseCase = OrderUseCase();
  final BankAccountUseCase _bankAccountUseCase = BankAccountUseCase();
  PaymentMethod? _selectedPaymentMethod;

  /// `null` tant que la liste n'est pas chargée, ou si son chargement a échoué :
  /// on n'affiche alors aucun select et l'API applique son compte par défaut.
  BankAccountsModel? _bankAccounts;
  bool _isLoadingBankAccounts = true;
  BankAccountModel? _selectedBankAccount;
  late OrderModel order;
  List<PaymentModel> _payments = [];
  bool _hasModifiedData = false;
  bool _isSubmitting = false;

  /// Clé d'idempotence du dernier paiement non abouti : renvoyée tant que le
  /// paiement saisi est identique (coupure réseau, double clic).
  final PendingIdempotencyKey _paymentKey = PendingIdempotencyKey();
  final List<PaymentMethod> _paymentMethods = [
    PaymentMethod(1, "CASH"),
    PaymentMethod(2, "CHECK"),
    PaymentMethod(3, "BANK_TRANSFER"),
    PaymentMethod(4, "ONLINE_PAYMENT"),
    PaymentMethod(5, "CREDIT_AND_DEBIT_CARDS"),
    PaymentMethod(6, "ADMINISTRATIVE_MANDATE"),
  ];
  final TextEditingController paymentDateController = TextEditingController();
  final TextEditingController _paymentAmountController =
      TextEditingController();

  @override
  void initState() {
    order = widget.order;
    selectedDate = DateTime.now();
    paymentDateController.text = _getDisplayableDate(selectedDate);
    _refreshPayments();
    _loadBankAccounts();
    super.initState();
  }

  Future<void> _loadBankAccounts() async {
    // Premier appel depuis initState : le flag est déjà à true, pas de setState.
    if (!_isLoadingBankAccounts) setState(() => _isLoadingBankAccounts = true);
    BankAccountsModel? accounts;
    try {
      accounts = await _bankAccountUseCase.getBankAccounts();
    } on ApiException catch (e) {
      snackbarKey.currentState?.showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: kRed));
    }
    if (!mounted) return;
    setState(() {
      _bankAccounts = accounts;
      // On garde la sélection si son compte existe toujours, sinon on présélectionne
      // le compte par défaut du réseau.
      _selectedBankAccount = accounts?.byCode(_selectedBankAccount?.code) ??
          accounts?.defaultAccount;
      _isLoadingBankAccounts = false;
    });
  }

  bool get _bankAccountSelectRequired =>
      _bankAccounts?.paymentSelectRequired ?? false;

  _refreshPayments() async {
    List<PaymentModel> response =
        await orderUseCase.getPayments(widget.order.id!);
    setState(() {
      _payments = response;
    });
  }

  traduction(String payment) {
    if (payment == 'CASH') return 'Espèces';
    if (payment == 'CHECK') return 'Chèque';
    if (payment == 'BANK_TRANSFER') return 'Virement';
    if (payment == 'ONLINE_PAYMENT') return 'Paiement en ligne';
    if (payment == 'CREDIT_AND_DEBIT_CARDS') return 'Carte bancaire';
    if (payment == 'ADMINISTRATIVE_MANDATE') return 'Mandat administratif';
    return '';
  }

  DateTime selectedDate = DateTime.now();
  _selectDate(BuildContext context) async {
    final DateTime? selected = await showArcDatePicker(
      context,
      helpText: 'Date du paiement',
      initialDate: selectedDate,
      firstDate: DateTime(2010),
      lastDate: DateTime(3000),
      initialEntryMode: DatePickerEntryMode.input,
    );
    if (selected != null && selected != selectedDate) {
      DateTime lastPaymentDate = selected;
      if (_payments.isNotEmpty) {
        lastPaymentDate = DateTime.parse(_payments.last.paymentDate!.toString())
            .subtract(const Duration(hours: 12));
      }
      if (selected.isAfter(lastPaymentDate) ||
          selected.isAtSameMomentAs(lastPaymentDate)) {
        setState(() {
          selectedDate = selected;
          paymentDateController.text = _getDisplayableDate(selectedDate);
        });
      } else {
        snackbarKey.currentState?.showSnackBar(const SnackBar(
            content: Text(
                "La date de paiement ne peut pas être antérieure à la date du dernier paiement.")));
      }
    }
  }

  String _getDisplayableDate(DateTime date) {
    String day = date.day > 9 ? date.day.toString() : "0${date.day.toString()}";
    String month =
        date.month > 9 ? date.month.toString() : "0${date.month.toString()}";
    return "$day/$month/${date.year}";
  }

  String _paymentDate(PaymentModel payment) =>
      DateFormater().modifyDate(payment.paymentDate!.toString()) ?? '';

  void _submitPayment([String? value]) {
    if (_bankAccountSelectRequired && _selectedBankAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Choisissez le compte sur lequel le paiement a été encaissé.')));
      return;
    }
    if (value != null) {
      final PaymentSubmissionRefusal? refusal = submitPaymentIfAcceptable(
        hasPaymentMethod: _selectedPaymentMethod != null,
        sumOfPayments: _payments.fold<num>(0, (sum, p) => sum + p.amount!),
        amountText: value,
        orderTotal: order.totalAmount!,
        send: _sendPayment,
      );
      if (refusal != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(refusal.message)));
      }
    }
  }

  Future<void> _sendPayment(double amount) async {
    final result = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return ArcDialog(
            icon: Icons.payments_outlined,
            title: 'Confirmation',
            content: Text(
                'Vous allez envoyer un paiement de $amount € à la date du ${_getDisplayableDate(selectedDate)}'
                '${_bankAccountSelectRequired ? ' sur le compte « ${_selectedBankAccount!.label} »' : ''} ?'),
            actions: <Widget>[
              OutlinedButton(
                  child: const Text('Annuler'),
                  onPressed: () => Navigator.of(context).pop(false)),
              FilledButton(
                  child: const Text('Valider'),
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  }),
            ],
          );
        });

    if (result == true) {
      await _addPayment(amount);
    }
  }

  Future _addPayment(double amount) async {
    setState(() => _isSubmitting = true);
    try {
      var inputFormat = DateFormat('dd/MM/yyyy');
      var inputDate = inputFormat.parse(paymentDateController.text);
      var outputFormat = DateFormat('yyyy-MM-dd');
      String dateFormated = outputFormat.format(inputDate);
      Map payment = {
        'id_entity': order.idEntity,
        'id_order': order.id,
        'payment_date': dateFormated,
        'amount': amount,
        'id_payment_method': _selectedPaymentMethod!.id,
        // Sans select, on n'envoie rien : l'API applique le compte imposé.
        if (_bankAccountSelectRequired)
          'bank_account_code': _selectedBankAccount!.code,
      };
      await orderUseCase.addPayment(payment,
          idempotencyKey: _paymentKey.keyFor(jsonEncode(payment)));
      _paymentKey.clear();
      _hasModifiedData = true;
      await _refreshPayments();
    } on ApiException catch (e) {
      _paymentKey.onError(e.code);
      snackbarKey.currentState?.showSnackBar(SnackBar(
          content: Text(e.message),
          backgroundColor: kRed,
          duration: const Duration(seconds: 8)));
      // Liste des comptes périmée (ou non chargée) : on la recharge pour réafficher
      // un select à jour.
      if (e.code == 'UNKNOWN_BANK_ACCOUNT' ||
          e.code == 'BANK_ACCOUNT_REQUIRED') {
        await _loadBankAccounts();
      }
      if (e.code == 'IDEMPOTENCY_REQUEST_IN_PROGRESS') {
        // Le premier envoi est encore traité : on relit la liste au lieu de
        // renvoyer (le bouton reste désactivé pendant l'attente).
        await Future.delayed(const Duration(seconds: 3));
        if (!mounted) return;
        _hasModifiedData = true;
        await _refreshPayments();
      }
      // Un autre poste a pu enregistrer un paiement entre-temps : le contrôle
      // local se basait sur une liste périmée.
      if (e.code == 'PAYMENT_EXCEEDS_ORDER_TOTAL') {
        await _refreshPayments();
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future _deletePayment(PaymentModel payment) async {
    final bool confirmed = await showArcConfirm(
      context,
      title: 'Supprimer un paiement',
      message:
          'Êtes-vous sûr de vouloir supprimer le paiement de ${payment.amount!.toStringAsFixed(2)} € du ${_paymentDate(payment)} ?',
      confirmLabel: 'Supprimer',
      danger: true,
    );

    if (confirmed != true) return;

    try {
      await orderUseCase.deletePayment(payment.id!);
      _hasModifiedData = true;
      await _refreshPayments();
      snackbarKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Paiement supprimé avec succès.'),
          backgroundColor: kGreen));
    } on ApiException catch (e) {
      snackbarKey.currentState?.showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: kRed));
    } catch (_) {
      snackbarKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Erreur lors de la suppression du paiement.'),
          backgroundColor: kRed));
    }
  }

  @override
  Widget build(BuildContext context) {
    num sumOfPayments = _payments.fold<num>(0, (sum, p) => sum + p.amount!);
    // Pour un réseau à un seul compte, la colonne n'apporte rien.
    final bool showBankAccount = _bankAccounts?.hasSeveralAccounts ?? false;

    return ArcDialog(
      icon: Icons.payments_outlined,
      title: 'Paiements',
      maxWidth: 1100,
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Table(
                border: TableBorder(
                  horizontalInside: const BorderSide(color: kBorder),
                ),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: kSurface2),
                    children: [
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(child: Text('Date'))),
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(child: Text('Méthode'))),
                      if (showBankAccount)
                        const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Center(child: Text('Compte'))),
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(child: Text('Montant'))),
                      const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(child: Text('Action'))),
                    ],
                  ),
                  ..._payments
                      .map((payment) => TableRow(
                            children: [
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Center(
                                      child: Text(
                                          '${DateFormater().modifyDate(payment.paymentDate!.toString())}'))),
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Center(
                                      child: Text(traduction(
                                    _paymentMethods
                                        .firstWhere(
                                          (m) =>
                                              m.id == payment.idPaymentMethod,
                                          orElse: () => PaymentMethod(0, ''),
                                        )
                                        .name,
                                  )))),
                              if (showBankAccount)
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0, horizontal: 4.0),
                                    child: Center(
                                        child: Text(
                                            _bankAccounts!.labelForCode(
                                                payment.bankAccountCode),
                                            textAlign: TextAlign.center))),
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                          payment.amount!.toStringAsFixed(2),
                                          style: ArcText.data()))),
                              Center(
                                child: IconButton(
                                  icon: const Icon(Icons.delete, color: kRed),
                                  tooltip: 'Supprimer le paiement',
                                  onPressed: () => _deletePayment(payment),
                                ),
                              ),
                            ],
                          ))
                      .toList(),
                ],
              ),
              const SizedBox(height: 20),
              if (_bankAccountSelectRequired &&
                  sumOfPayments < order.totalAmount!) ...[
                DropdownButton<BankAccountModel>(
                  isExpanded: true,
                  hint: const Text('Compte encaisseur'),
                  value: _selectedBankAccount,
                  onChanged: (BankAccountModel? account) =>
                      setState(() => _selectedBankAccount = account),
                  items: _bankAccounts!.accounts
                      .map((account) => DropdownMenuItem<BankAccountModel>(
                          value: account,
                          child: Text(account.selectLabel,
                              overflow: TextOverflow.ellipsis)))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
              if (_payments.fold<num>(0, (sum, p) => sum + p.amount!) <
                  order.totalAmount!)
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: NeoButton(
                          width: 100,
                          height: 40,
                          verticalPadding: 0,
                          horizontalPadding: 0,
                          fontSize: 14,
                          // Affiche la date retenue : cliquer dessus la modifie.
                          text: paymentDateController.text,
                          backgroundColor: kBlue,
                          // Texte blanc : le navy par défaut ne se lit pas
                          // sur ce fond.
                          textColor: Colors.white,
                          foregroundColor: Colors.white,
                          onPressed: () => _selectDate(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: DropdownButton<PaymentMethod>(
                            underline: const SizedBox(),
                            isExpanded: true,
                            hint: const Text("Méthode"),
                            value: _selectedPaymentMethod,
                            onChanged: (PaymentMethod? newValue) => setState(
                                () => _selectedPaymentMethod = newValue),
                            items: _paymentMethods.map((PaymentMethod method) {
                              return DropdownMenuItem<PaymentMethod>(
                                  value: method,
                                  child: Text(traduction(method.name)));
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: TextFormField(
                          decoration: const InputDecoration(
                              labelText: 'Ajouter un paiement'),
                          keyboardType: TextInputType.number,
                          controller: _paymentAmountController,
                          onFieldSubmitted: (value) => _submitPayment(value),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: _isSubmitting || _isLoadingBankAccounts
                            ? const SizedBox(
                                height: 40,
                                child: Center(
                                  child: SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: TribuneoLoader(),
                                  ),
                                ),
                              )
                            : NeoButton(
                                width: 100,
                                height: 40,
                                onPressed: () => _submitPayment(
                                    _paymentAmountController.text),
                                text: "Valider"),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 40),
              const Divider(),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SelectableText('Montant payé:'),
                  SelectableText('$sumOfPayments / ${order.totalAmount}')
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(_hasModifiedData),
            child: const Text('Fermer')),
      ],
    );
  }
}
