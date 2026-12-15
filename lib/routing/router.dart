import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/card_detail/widgets/detail_transition.dart';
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
      GoRoute(
        path: Routes.cardPattern,
        pageBuilder: (context, state) => detailPage(
          context,
          key: state.pageKey,
          child: CardDetailScreen(
            occasionId: state.pathParameters['occasionId']!,
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
