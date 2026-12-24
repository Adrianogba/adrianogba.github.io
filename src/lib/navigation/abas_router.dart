import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../screens/portfolio_page.dart';

/// Endereço de cada aba (/#/portfolio, /#/curriculo): o endereço manda na aba
/// e a aba no endereço. Um link direto abre na aba certa, e voltar e avançar
/// no navegador trocam de aba em vez de empilhar páginas.
class AbasRouteParser extends RouteInformationParser<int> {
  const AbasRouteParser();

  @override
  Future<int> parseRouteInformation(RouteInformation routeInformation) => SynchronousFuture(PortfolioPage.abaDaRota(routeInformation.uri.path));

  @override
  RouteInformation restoreRouteInformation(int configuration) => RouteInformation(uri: Uri(path: PortfolioPage.rotas[configuration]));
}

class AbasRouterDelegate extends RouterDelegate<int> with ChangeNotifier, PopNavigatorRouterDelegateMixin<int> {
  AbasRouterDelegate({this.observers = const []});

  final List<NavigatorObserver> observers;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  int _aba = 0;

  @override
  int get currentConfiguration => _aba;

  void _trocar(int aba) {
    if (aba == _aba) return;
    _aba = aba;
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(int configuration) {
    _trocar(configuration);
    return SynchronousFuture(null);
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      observers: observers,
      pages: [
        MaterialPage(
          name: '/',
          child: PortfolioPage(aba: _aba, aoTrocarAba: _trocar),
        ),
      ],
      onDidRemovePage: (_) {},
    );
  }
}
