import 'dart:async';

import 'package:back_office_tribuneo_v2/presentation/widgets/tribuneo_loader.dart';
import 'package:flutter/material.dart';

class LoadingDialog extends StatelessWidget {
  final String loadingText;

  const LoadingDialog({Key? key, required this.loadingText}) : super(key: key);

  /// Affiche le dialogue (non refermable) pendant [task], puis le ferme, que
  /// la tâche réussisse ou non.
  static Future<T> run<T>(
      BuildContext context, String loadingText, Future<T> Function() task,
      {Listenable? dismissOn}) async {
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierDismissible: false,
      builder: (_) => PopScope(
          canPop: false, child: LoadingDialog(loadingText: loadingText)),
    );
    unawaited(navigator.push(route));
    void dismiss() {
      if (navigator.mounted && route.isActive) navigator.removeRoute(route);
    }

    void dismissLater() => scheduleMicrotask(dismiss);
    dismissOn?.addListener(dismissLater);
    try {
      return await task();
    } finally {
      dismissOn?.removeListener(dismissLater);
      dismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Row(
        children: <Widget>[
          const TribuneoLoader(),
          const SizedBox(width: 20),
          Text(loadingText),
        ],
      ),
    );
  }
}
