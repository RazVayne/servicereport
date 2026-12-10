import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:servicereport/signals/signal_connectivity_plus.dart';
import 'package:servicereport/signals/signal_google_sign_in.dart';
import 'package:servicereport/signals/signal_sqflite.dart';
import 'package:servicereport/ui/permanent/ui_perm_bottom_nav_bar.dart';
import 'package:servicereport/ui/routes/ui_route_form_report.dart';
import 'package:servicereport/ui/routes/ui_route_home.dart';
import 'package:servicereport/ui/routes/ui_route_reports.dart';
import 'package:servicereport/ui/routes/ui_route_no_connection.dart';
import 'package:shared_preferences/shared_preferences.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
late final SharedPreferencesWithCache sharedPrefs;

final signalConnectivityPlus = SignalConnectivityPlus();
final signalGoogleSignIn = SignalGoogleSignIn();
final signalSqflite = SignalSqflite();

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  //FLUTTER NATIVE SPLASH
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  //FLUTTER NATIVE SPLASH

  sharedPrefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  await signalConnectivityPlus.initConnection();
  await signalSqflite.reportsListFuture.refresh();

  runApp(const MainApp());
}

final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      restorationScopeId: 'router',
      pageBuilder: (context, state, navigationShell) {
        return MaterialPage(
          child: FScaffold(
            footer: UiPermBottomNavBar(
              statefulNavigationShell: navigationShell,
            ),
            childPad: false,
            child: navigationShell,
          ),
        );
      },
      branches: [
        StatefulShellBranch(
          restorationScopeId: 'homeRoute',
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (context, state) {
                return CustomTransitionPage<void>(
                  key: state.pageKey,
                  child: UiRouteHome(),
                  transitionDuration: const Duration(milliseconds: 200),
                  transitionsBuilder:
                      (
                        BuildContext context,
                        Animation<double> animation,
                        Animation<double> secondaryAnimation,
                        Widget child,
                      ) {
                        return FadeTransition(
                          opacity: CurveTween(
                            curve: Curves.easeInOut,
                          ).animate(animation),
                          child: child,
                        );
                      },
                );
              },
            ),
            GoRoute(
              path: '/home/add_service_report',
              pageBuilder: (context, state) {
                final extra = state.extra as Map<String, dynamic>;
                return CustomTransitionPage<void>(
                  key: state.pageKey,
                  child: UiRouteFormReport(
                    extra['classReport'],
                    extra['isUpdate'],
                  ),
                  transitionDuration: const Duration(milliseconds: 200),
                  transitionsBuilder:
                      (
                        BuildContext context,
                        Animation<double> animation,
                        Animation<double> secondaryAnimation,
                        Widget child,
                      ) {
                        return FadeTransition(
                          opacity: CurveTween(
                            curve: Curves.easeInOut,
                          ).animate(animation),
                          child: child,
                        );
                      },
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          restorationScopeId: 'reportsRoute',
          routes: [
            GoRoute(
              path: '/reports',
              pageBuilder: (context, state) {
                return CustomTransitionPage<void>(
                  key: state.pageKey,
                  child: UiRouteReports(),
                  transitionDuration: const Duration(milliseconds: 200),
                  transitionsBuilder:
                      (
                        BuildContext context,
                        Animation<double> animation,
                        Animation<double> secondaryAnimation,
                        Widget child,
                      ) {
                        return FadeTransition(
                          opacity: CurveTween(
                            curve: Curves.easeInOut,
                          ).animate(animation),
                          child: child,
                        );
                      },
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          restorationScopeId: 'settingsRoute',
          routes: [
            GoRoute(
              path: '/settings',
              pageBuilder: (context, state) {
                return CustomTransitionPage<void>(
                  key: state.pageKey,
                  child: UiRouteReports(),
                  transitionDuration: const Duration(milliseconds: 200),
                  transitionsBuilder:
                      (
                        BuildContext context,
                        Animation<double> animation,
                        Animation<double> secondaryAnimation,
                        Widget child,
                      ) {
                        return FadeTransition(
                          opacity: CurveTween(
                            curve: Curves.easeInOut,
                          ).animate(animation),
                          child: child,
                        );
                      },
                );
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/no_connection',
      pageBuilder: (context, state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: UiRouteNoConnection(),
          transitionDuration: const Duration(milliseconds: 200),
          transitionsBuilder:
              (
                BuildContext context,
                Animation<double> animation,
                Animation<double> secondaryAnimation,
                Widget child,
              ) {
                return FadeTransition(
                  opacity: CurveTween(
                    curve: Curves.easeInOut,
                  ).animate(animation),
                  child: child,
                );
              },
        );
      },
    ),
  ],
  refreshListenable: signalConnectivityPlus.isConnected,
  redirect: (context, state) {
    final isOnline = signalConnectivityPlus.isConnected.value;
    final isGoingToNoConnection = state.matchedLocation == '/no_connection';
    if (!isOnline && !isGoingToNoConnection) {
      return '/no_connection';
    } else if (isOnline && isGoingToNoConnection) {
      return '/home';
    } else {
      return null;
    }
  },
);

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final (lightTheme, darkTheme) =
        const <TargetPlatform>{
          .android,
          .iOS,
          .fuchsia,
        }.contains(defaultTargetPlatform)
        ? (FTheme.neutral.light.touch, FTheme.neutral.dark.touch)
        : (FTheme.neutral.light.desktop, FTheme.neutral.dark.desktop);

    return MaterialApp.router(
      title: 'ServiceReport',
      theme: lightTheme.toApproximateMaterialTheme(),
      darkTheme: darkTheme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: Theme.brightnessOf(context) == .light ? lightTheme : darkTheme,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      routerConfig: router,
    );
  }
}
