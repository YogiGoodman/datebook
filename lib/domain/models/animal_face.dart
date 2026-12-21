import 'package:datebook/domain/models/occasion.dart';

/// A ready-made face a card can take instead of a photo, bundled from
/// Fluent Emoji 3D (spec 020). Once chosen it is stored as a photo, so a
/// card never refers to one. Values are in the grid's order.
enum AnimalFace {
  /// A bear and a cat with a heart, offered on anniversaries only.
  couple('couple'),
  bear('bear'),
  bunny('bunny'),
  cat('cat'),
  puppy('puppy'),
  panda('panda'),
  koala('koala'),
  lion('lion'),
  monkey('monkey'),
  hamster('hamster'),
  frog('frog'),
  owl('owl'),
  penguin('penguin'),
  pig('pig'),
  mouse('mouse'),
  tiger('tiger'),
  raccoon('raccoon'),
  cow('cow'),
  chick('chick'),
  polarBear('polar_bear'),
  octopus('octopus');

  const AnimalFace(this._file);

  final String _file;

  /// The bundled image: a JPEG at the sphere's size at 3x.
  String get asset => 'assets/avatars/$_file.jpg';

  /// The faces offered on a card of [kind]: none on "In memory" and Other
  /// days (FR-012), the couple first on an anniversary (story 4).
  static List<AnimalFace> offeredFor(OccasionKind kind) => switch (kind) {
    OccasionKind.anniversary => values,
    OccasionKind.birthday => [
      for (final face in values)
        if (face != couple) face,
    ],
    OccasionKind.memorial || OccasionKind.other => const [],
  };
}
