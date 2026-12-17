import 'package:datebook/data/repositories/card/card_repository.dart';
import 'package:datebook/data/repositories/photos/photo_repository.dart';
import 'package:datebook/utils/result.dart';

/// Deletes a card, and an anniversary's own photo with it (spec 018).
final class DeleteCard {
  DeleteCard({required this._cards, required this._photos});

  final CardRepository _cards;
  final PhotoRepository _photos;

  /// False when the delete failed.
  Future<bool> call(String occasionId) async {
    final deleted = await _cards.deleteOccasion(occasionId);
    if (deleted case Ok(value: final photo?)) await _photos.delete(photo);
    return deleted is Ok;
  }
}
