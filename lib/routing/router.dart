import 'package:datebook/domain/contract/calendar_reader.dart';
import 'package:datebook/domain/contract/export_set.dart';
import 'package:datebook/routing/routes.dart';
import 'package:datebook/ui/card_detail/widgets/card_detail_screen.dart';
import 'package:datebook/ui/card_detail/widgets/detail_transition.dart';
import 'package:datebook/ui/card_editor/widgets/card_editor_screen.dart';
import 'package:datebook/ui/circles/widgets/circle_screen.dart';
import 'package:datebook/ui/circles/widgets/circle_sheet.dart';
import 'package:datebook/ui/circles/widgets/circle_transition.dart';
import 'package:datebook/ui/coming_up/widgets/coming_up_screen.dart';
import 'package:datebook/ui/core/ui/sheet_transition.dart';
import 'package:datebook/ui/export/widgets/export_sheet.dart';
import 'package:datebook/ui/import/view_models/import_view_model.dart';
import 'package:datebook/ui/import/widgets/calendar_pick_sheet.dart';
import 'package:datebook/ui/import/widgets/import_sheet.dart';
import 'package:datebook/ui/settings/widgets/settings_screen.dart';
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
          imported: state.uri.queryParameters['from'] == 'import',
        ),
      ),
      GoRoute(
        path: Routes.importPreview,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: ImportSheet(request: state.extra! as ImportRequest),
        ),
      ),
      GoRoute(
        path: Routes.importCalendars,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: CalendarPickSheet(
            calendars: state.extra! as List<DeviceCalendarEntry>,
          ),
        ),
      ),
      GoRoute(
        path: Routes.export,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: ExportSheet(format: state.extra! as ExportFormat),
        ),
      ),
      GoRoute(
        path: Routes.settings,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: Routes.newCirclePath,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: CircleSheet(
            target: (
              circleId: null,
              personIds: [
                ...?state.uri.queryParameters['people']
                    ?.split(',')
                    .where((id) => id.isNotEmpty),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.editCirclePattern,
        pageBuilder: (context, state) {
          final circleId = state.pathParameters['circleId']!;
          return sheetPage(
            context,
            key: state.pageKey,
            child: CircleSheet(
              target: (circleId: circleId, personIds: const []),
              // The editor takes the sheet's place, the circle filled in.
              onNewCard: () =>
                  context.pushReplacement(Routes.newCard(circleId: circleId)),
            ),
          );
        },
      ),
      // After New circle, whose path this pattern would also match.
      GoRoute(
        path: Routes.circlePattern,
        pageBuilder: (context, state) => circlePage(
          context,
          key: state.pageKey,
          child: CircleScreen(circleId: state.pathParameters['circleId']!),
        ),
      ),
      // Before the detail, whose pattern would also match `new`.
      GoRoute(
        path: Routes.newCardPath,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: CardEditorScreen(
            target: (
              occasionId: null,
              circleId: state.uri.queryParameters['circleId'],
              name: state.uri.queryParameters['name'],
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.editCardPattern,
        pageBuilder: (context, state) => sheetPage(
          context,
          key: state.pageKey,
          child: CardEditorScreen(
            target: (
              occasionId: state.pathParameters['occasionId'],
              circleId: null,
              name: null,
            ),
          ),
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
