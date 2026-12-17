abstract final class Routes {
  static const comingUp = '/coming-up';
  static const cardPattern = '/card/:occasionId';
  static const newCardPath = '/card/new';
  static const editCardPattern = '/card/:occasionId/edit';
  static const settings = '/settings';

  static const newCirclePath = '/circles/new';
  static const circlePattern = '/circles/:circleId';
  static const editCirclePattern = '/circles/:circleId/edit';

  /// New circle, optionally with a card's people ticked (spec 010 story
  /// 3.2).
  static String newCircle({List<String> personIds = const []}) => Uri(
    path: newCirclePath,
    queryParameters: personIds.isEmpty ? null : {'people': personIds.join(',')},
  ).toString();

  /// Inside a circle (spec 010 story 2).
  static String circle(String circleId) =>
      '/circles/${Uri.encodeComponent(circleId)}';

  static String editCircle(String circleId) =>
      '/circles/${Uri.encodeComponent(circleId)}/edit';

  /// The editor for a new card, optionally in a circle (spec 007 FR-001) or
  /// with a name typed in search (spec 011 story 1.3).
  static String newCard({String? circleId, String? name}) {
    final query = {'circleId': ?circleId, 'name': ?name};
    return Uri(
      path: newCardPath,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  static String editCard(String occasionId) =>
      '/card/${Uri.encodeComponent(occasionId)}/edit';

  /// A card's detail (spec 006 FR-001).
  static String card(String occasionId) =>
      '/card/${Uri.encodeComponent(occasionId)}';

  /// Coming up with [occasionId] in front; [imported] cards may be followed
  /// by the notifications explanation (spec 012 story 1.3).
  static String comingUpAt(String occasionId, {bool imported = false}) => Uri(
    path: comingUp,
    queryParameters: {'card': occasionId, if (imported) 'from': 'import'},
  ).toString();

  /// The import preview, with its `ImportRequest` as the route's extra.
  static const importPreview = '/import';
  static const importCalendars = '/import/calendars';

  /// The export grid, with its `ExportFormat` as the route's extra.
  static const export = '/export';
}

/// Which card Coming up opens on, from a reminder's route (spec 005 story 5).
sealed class ComingUpFocus {
  const ComingUpFocus();

  /// Null when neither `month` (`2027-01`) nor `card` is given, or `month` is
  /// malformed.
  static ComingUpFocus? parse(Map<String, String> query) {
    if (query['card'] case final id? when id.isNotEmpty) return FocusCard(id);
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(query['month'] ?? '');
    if (match == null) return null;
    final month = int.parse(match.group(2)!);
    if (month < 1 || month > 12) return null;
    return FocusMonth(int.parse(match.group(1)!), month);
  }
}

final class FocusMonth extends ComingUpFocus {
  const FocusMonth(this.year, this.month);

  final int year;
  final int month;

  @override
  bool operator ==(Object other) =>
      other is FocusMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}

final class FocusCard extends ComingUpFocus {
  const FocusCard(this.occasionId);

  final String occasionId;

  @override
  bool operator ==(Object other) =>
      other is FocusCard && other.occasionId == occasionId;

  @override
  int get hashCode => occasionId.hashCode;
}
