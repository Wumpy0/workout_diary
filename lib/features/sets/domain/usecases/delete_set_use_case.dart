import '../repositories/set_repository.dart';

import 'set_exception.dart';

class DeleteSetUseCase {
  final SetRepository _setRepository;

  DeleteSetUseCase({required SetRepository setRepository})
      : _setRepository = setRepository;

  Future<void> call(int setId) async {
    try {
      if (await _setRepository.deleteSet(setId) == 0) {
        throw SetNotFoundException();
      }
    } on SetException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
          SetException('Не удалось удалить подход'), stack);
    }
  }
}
