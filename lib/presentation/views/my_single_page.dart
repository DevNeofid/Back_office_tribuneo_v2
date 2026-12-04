import 'package:back_office_tribuneo_v2/presentation/widgets/tribuneo_loader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:back_office_tribuneo_v2/config/responsive.dart';
import 'package:back_office_tribuneo_v2/config/size_config.dart';
import 'package:back_office_tribuneo_v2/core/notifiers/screen_open_requests.dart';
import 'package:back_office_tribuneo_v2/data/local/storage_function.dart';
import 'package:back_office_tribuneo_v2/domain/models/assistant_model.dart';
import 'package:back_office_tribuneo_v2/domain/repositories/assistant_repository.dart';
import 'package:back_office_tribuneo_v2/domain/usecases/main_usecase.dart';
import 'package:back_office_tribuneo_v2/domain/usecases/transfer_order_usecase.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/_global.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/common.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/invoice_download.dart';
import 'package:back_office_tribuneo_v2/presentation/utils/url_opener.dart';
import 'package:back_office_tribuneo_v2/presentation/views/accounting_entries.dart';
import 'package:back_office_tribuneo_v2/presentation/views/customers_content_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/dashboard_content_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/merchant_import_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/document_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/next_transfer_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/orders_content_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/partners_content_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/sector_activity_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/stats_view.dart';
import 'package:back_office_tribuneo_v2/presentation/views/transfert_order_view.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/assistant/assistant_controller.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/assistant/assistant_deep_link.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/assistant/assistant_docked_panel.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/assistant/assistant_overlay.dart';
import 'package:back_office_tribuneo_v2/presentation/widgets/arc/arc.dart';

class MySinglePage extends StatefulWidget {
  const MySinglePage({super.key});

  @override
  State<MySinglePage> createState() => MySinglePageState();

  static MySinglePageState of(BuildContext context) {
    return context.findAncestorStateOfType<MySinglePageState>()!;
  }

  static MySinglePageState? maybeOf(BuildContext context) {
    return context.findAncestorStateOfType<MySinglePageState>();
  }
}

class MySinglePageState extends State<MySinglePage> {
  String selectedMenu = 'dashboard';
  String contentTitle = 'Dashboard';
  late Widget content = const DashboardContentView();

  final GlobalKey<ScaffoldState> _drawerKey = GlobalKey();

  final StorageFunction _storageFunction = StorageFunction();
  bool loadedData = false;
  bool showRefundNotification = false;

  dataRecovery() async {
    await _storageFunction.readLastViewedMenu().then((lastView) => {
          if (lastView != null &&
              (lastView.toString() != selectedMenu ||
                  lastView.toString() == 'dashboard'))
            {
              selectedMenu = lastView.toString(),
              for (int i = 0; i < menuItems.length; i++)
                {
                  if (menuItems[i]!['name'] == selectedMenu)
                    {
                      contentTitle = menuItems[i]!['title'],
                      content = menuItems[i]!['content'],
                    }
                },
              setState(() {
                loadedData = true;
              })
            }
          else
            {
              setState(() {
                loadedData = true;
              })
            }
        });
  }

  final Map<int, Map<String, dynamic>> menuItems = {
    0: {
      "name": "dashboard",
      "title": "Tableau de bord",
      "short": "Accueil",
      "content": const DashboardContentView(),
      "icon": Icons.home_rounded,
    },
    1: {
      "name": "customer",
      "title": "Liste des clients",
      "short": "Clients",
      "content": CustomersContentView(),
      "icon": Icons.people_alt_outlined,
      // La liste défile dans sa carte, la fiche client reste visible à droite.
      "fullHeight": true,
    },
    2: {
      "name": "orders",
      "title": "Liste des commandes",
      "short": "Commandes",
      "content": const OrdersContentView(),
      "icon": Icons.receipt_long_outlined,
      // Tableau à 11 colonnes : il profite de toute la largeur de l'écran.
      "wide": true,
    },
    3: {
      "name": "partner",
      "title": "Liste des magasins partenaires",
      "short": "Partenaires",
      "content": const PartnersContentView(),
      "icon": Icons.storefront_outlined,
    },
    4: {
      "name": "merchantImport",
      "title": "Import de commerçants",
      "short": "Import",
      "content": const MerchantImportView(),
      "icon": Icons.upload_file_outlined,
      // La grille d'import gère son propre défilement : pas de défilement de
      // page, le contenu occupe la hauteur restante.
      "fullHeight": true,
    },
    5: {
      "name": "activitySectors",
      "title": "Secteurs d'activité",
      "short": "Secteurs",
      "content": const SectorActivityView(),
      "icon": Icons.sell_outlined,
    },
    6: {
      "name": "document",
      "title": "Documents",
      "short": "Documents",
      "content": const DocumentsContentView(),
      "icon": Icons.description_outlined,
    },
    7: {
      "name": "bankTransfertOrder",
      "title": "Historique d'ordres de virement bancaire",
      "short": "Virements",
      "content": const TranferOrderView(),
      "icon": Icons.swap_horiz_rounded,
    },
    // Nom « refund » conservé : c'est lui qui est mémorisé comme dernier menu ouvert.
    8: {
      "name": "refund",
      "title": "Prochain virement",
      "short": "Prochain virement",
      "content": const NextTransferView(),
      "icon": Icons.euro_rounded,
    },
    9: {
      "name": "accountingentries",
      "title": "Écritures comptables",
      "short": "Écritures",
      "content": const AccountingEntriesView(),
      "icon": Icons.table_chart_outlined,
    },
    10: {
      "name": "stats",
      "title": "Statistiques",
      "short": "Statistiques",
      "content": const StatsContentView(),
      "icon": Icons.bar_chart_rounded,
    },
  };

  /// Ordre et groupes du menu latéral (noms de [menuItems]).
  static const List<(String?, List<String>)> _menuGroups = [
    (null, ['dashboard']),
    ('RÉSEAU', ['customer', 'partner', 'orders', 'merchantImport', 'activitySectors']),
    ('FINANCE', ['refund', 'bankTransfertOrder', 'accountingentries', 'document']),
    ('ANALYSE', ['stats']),
  ];

  Future<void> checkForNewRefunds() async {
    // Pastille : au moins une demande prête à être payée au prochain virement.
    // Ce poll tourne à chaque changement de menu et peut légitimement échouer
    // (timeout réseau, réseau mal configuré) : il ne doit jamais remonter d'erreur
    // non capturée ni bloquer la navigation.
    try {
      final bool hasRefundsToPay =
          await TransferOrderUseCase().hasRefundsToPay();
      if (hasRefundsToPay && mounted) {
        setState(() {
          showRefundNotification = true;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('###DEBUG### checkForNewRefunds ignoré : $e');
      }
    }
  }

  /// Écran affiché avant de quitter le menu courant : `false` pour rester
  /// (ex. corrections de l'import encore en cours d'enregistrement).
  Future<bool> Function()? _leaveGuard;

  /// Branché par l'écran affiché ; [guard] `null` le retire.
  void setLeaveGuard(Future<bool> Function()? guard) => _leaveGuard = guard;

  /// Retire [guard] s'il est encore celui en place.
  void clearLeaveGuard(Future<bool> Function() guard) {
    if (_leaveGuard == guard) _leaveGuard = null;
  }

  /// Menus affichés précédemment, le plus récent en dernier : la flèche
  /// « retour » du navigateur y revient au lieu de quitter le back-office.
  final List<String> _history = [];
  static const int _historyMax = 50;

  /// Affiche le menu nommé [name] (`menuItems[*]['name']`).
  void openMenu(String name) {
    final int? index = _indexOf(name);
    if (index != null) callBackMenu(index);
  }

  int? _indexOf(String name) => menuItems.entries
      .where((entry) => entry.value['name'] == name)
      .firstOrNull
      ?.key;

  /// Retour navigateur : revient au menu précédent (le garde-fou de l'écran
  /// courant peut refuser, l'historique est alors conservé).
  Future<void> _goBack() async {
    while (_history.isNotEmpty) {
      final int? index = _indexOf(_history.last);
      if (index == null) {
        _history.removeLast();
        continue;
      }
      if (await callBackMenu(index, fromHistory: true)) {
        _history.removeLast();
        if (mounted) setState(() {});
      }
      return;
    }
  }

  /// Affiche le menu d'index [indexContent] ; `false` si le garde-fou de
  /// l'écran courant a refusé de le quitter. [fromHistory] : retour
  /// navigateur, le menu quitté n'est pas ajouté à l'historique.
  Future<bool> callBackMenu(int indexContent,
      {bool fromHistory = false,
      ScreenOpenRequest? openRequest,
      bool Function()? scopeCurrent}) async {
    final String target = menuItems[indexContent]!['name'];
    final Future<bool> Function()? guard = _leaveGuard;
    if (guard != null && target != selectedMenu) {
      if (!await guard() || !mounted || scopeCurrent?.call() == false) return false;
      _leaveGuard = null;
    }
    if (!fromHistory && target != selectedMenu) {
      _history.add(selectedMenu);
      if (_history.length > _historyMax) _history.removeAt(0);
    }
    if (kDebugMode) {
      print("###DEBUG###");
      print(
          "###DEBUG### CALL BACK MENU clickedMenu = ${menuItems[indexContent]!['name']}");
      print("###DEBUG###");
    }
    _storageFunction
        .saveLastViewedMenu(menuItems[indexContent]!['name'].toString());
    if (openRequest != null) _openRequests.request(openRequest);
    setState(() {
      selectedMenu = menuItems[indexContent]!['name'];
      content = menuItems[indexContent]!['content'];
      contentTitle = menuItems[indexContent]!['title'];
      // Notification of new refunds
      if (selectedMenu == 'refund') {
        showRefundNotification = false;
      } else {
        checkForNewRefunds();
      }
    });
    return true;
  }

  Widget _buildMenu() {
    Map<String, dynamic> item(String name) =>
        menuItems.values.firstWhere((entry) => entry['name'] == name);
    return ArcSidebar(
      selected: selectedMenu,
      onSelect: openMenu,
      userName: globalNetworkName,
      onSignOut: _signOut,
      groups: [
        for (final (title, names) in _menuGroups)
          ArcNavGroup(title, [
            for (final name in names)
              ArcNavItem(
                name: name,
                label: item(name)['short'],
                icon: item(name)['icon'],
                badge: name == 'refund' && showRefundNotification ? '1' : null,
              ),
          ]),
      ],
    );
  }

  Future<void> _signOut() async {
    await MainUseCase().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  AssistantController? _assistant;
  int _assistantEpoch = 0;
  final ScreenOpenRequests _openRequests = ScreenOpenRequests();

  /// Conversation Néo contextuelle (comparaison de l'import de commerçants)
  /// affichée dans le bouton flottant.
  AssistantDockedPanel _dockedAssistant = AssistantDockedPanel();

  /// Deep-link de l'assistant : affiche le menu cible et lui transmet la
  /// demande d'ouverture (élément, onglet) s'il y en a une.
  void _openAssistantLink(AssistantLinkBlock link, int epoch) {
    final AssistantDeepLink? target = AssistantDeepLink.fromLink(link);
    if (target == null) return;
    final int? index = menuItems.entries
        .where((entry) => entry.value['name'] == target.menu)
        .firstOrNull
        ?.key;
    if (index == null) return;
    callBackMenu(index,
        openRequest: target.request, scopeCurrent: () => _isAssistantScope(epoch));
  }

  void _refreshAssistantScope() {
    final epoch = ++_assistantEpoch;
    final previous = _assistant;
    _assistant = null;
    previous?.dispose();
    _openRequests.clear();
    _dockedAssistant.dismiss();
    _dockedAssistant.dispose();
    _dockedAssistant = AssistantDockedPanel();
    setState(() {});
    if (!StorageFunction.sessionChanging) _loadAssistant(epoch);
  }

  bool _isAssistantScope(int epoch) =>
      mounted && _assistantEpoch == epoch && !StorageFunction.sessionChanging;

  Future<void> _loadAssistant(int epoch) async {
    final tenant = AssistantRepository.gatewayReady
        ? await ApiAssistantRepository().availableTenant()
        : null;
    if (!_isAssistantScope(epoch) ||
        (tenant == null && (AssistantRepository.gatewayReady || !AssistantRepository.demoEnabled))) return;
    final assistant = AssistantController(
        repository: AssistantRepository(expectedTenant: tenant))
      ..onNavigate = (link) {
        if (_isAssistantScope(epoch)) _openAssistantLink(link, epoch);
      }
      ..onDownloadDocument = (document) {
        if (tenant == null || !_isAssistantScope(epoch)) return;
        downloadOrderInvoice(context, document.idOrder,
            fallbackName: 'Facture_${document.idOrder}',
            tenant: tenant,
            isCurrent: () => _isAssistantScope(epoch),
            dismissOn: StorageFunction.sessionEpoch);
      }
      ..onOpenUrl = (url) {
        if (_isAssistantScope(epoch)) openExternalUrl(url);
      };
    setState(() => _assistant = assistant);
    await assistant.load();
  }

  @override
  void initState() {
    super.initState();
    dataRecovery();
    checkForNewRefunds();
    if (AssistantRepository.visible) {
      StorageFunction.sessionEpoch.addListener(_refreshAssistantScope);
      _loadAssistant(_assistantEpoch);
    }
  }

  @override
  void dispose() {
    if (AssistantRepository.visible) {
      StorageFunction.sessionEpoch.removeListener(_refreshAssistantScope);
    }
    _assistant?.dispose();
    _openRequests.dispose();
    _dockedAssistant.dispose();
    super.dispose();
  }

  /* Test Graph - End */
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    final assistant = _assistant;
    final scaffold = _buildScaffold(context, showAssistant: assistant != null);
    return ChangeNotifierProvider<ScreenOpenRequests>.value(
      value: _openRequests,
      child: assistant == null
          ? scaffold
          : ChangeNotifierProvider<AssistantController>.value(
              key: ValueKey(_assistantEpoch),
              value: assistant,
              child: AssistantDockedScope(docked: _dockedAssistant, child: scaffold),
            ),
    );
  }

  Widget _buildScaffold(BuildContext context, {required bool showAssistant}) {
    final bool desktop = Responsive.isDesktop(context);
    // Retour navigateur : tant qu'il reste un menu précédent, on y revient ;
    // historique vide, le retour quitte le back-office comme avant.
    return PopScope(
      canPop: _history.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: _scaffold(context, desktop, showAssistant: showAssistant),
    );
  }

  Widget _scaffold(BuildContext context, bool desktop, {required bool showAssistant}) {
    return Scaffold(
      key: _drawerKey,
      drawer: desktop ? null : Drawer(width: kSidebarWidth, child: _buildMenu()),
      appBar: desktop
          ? null
          : AppBar(
              backgroundColor: kNavy900,
              foregroundColor: Colors.white,
              elevation: 0,
              title: const ArcWordmark(height: 20),
              leading: IconButton(
                  tooltip: 'Menu',
                  onPressed: () => _drawerKey.currentState?.openDrawer(),
                  icon: const Icon(Icons.menu_rounded, color: Colors.white)),
            ),
      body: Stack(
        children: [
          KeyedSubtree(key: ValueKey(_assistantEpoch), child: _buildContent(context, desktop)),
          if (showAssistant)
            Positioned.fill(child: AssistantOverlay(docked: _dockedAssistant)),
        ],
      ),
    );
  }

  /// Le menu affiché gère son propre défilement (grille d'import).
  bool get _isFullHeight => menuItems.values.any(
      (item) => item['name'] == selectedMenu && item['fullHeight'] == true);

  /// Le menu affiché a un grand tableau : largeur de contenu élargie.
  bool get _isWide => menuItems.values
      .any((item) => item['name'] == selectedMenu && item['wide'] == true);

  /// Marges du contenu ; chaque écran affiche son propre [ArcPageHeader].
  static const EdgeInsets _contentPadding = kPageContentPadding;

  Widget _buildContent(BuildContext context, bool desktop) {
    final Widget body;
    if (!loadedData) {
      body = const Center(child: TribuneoLoader());
    } else if (_isFullHeight) {
      body = content;
    } else {
      body = SingleChildScrollView(
        padding: _contentPadding,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: _isWide ? kContentWideMaxWidth : kContentMaxWidth),
            child: content,
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (desktop) _buildMenu(),
        Expanded(child: SafeArea(child: body)),
      ],
    );
  }
}
