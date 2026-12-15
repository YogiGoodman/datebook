import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/coming_up/widgets/coming_up_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Notification payloads are paths in this router (A6).
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.comingUp,
    routes: [
      GoRoute(
        path: Routes.comingUp,
        builder: (context, state) => ComingUpScreen(
          focus: ComingUpFocus.parse(state.uri.queryParameters),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
