import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/coming_up/widgets/coming_up_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The app's one router. Notification payloads are paths in it, so opening
/// from a reminder uses the same path as any other link (A6).
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.comingUp,
    routes: [
      GoRoute(
        path: Routes.comingUp,
        builder: (context, state) => const ComingUpScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
