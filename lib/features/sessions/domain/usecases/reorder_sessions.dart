import '../repositories/session_repository.dart';

class ReorderSessions {
  const ReorderSessions(this._repository);

  final SessionRepository _repository;

  Future<void> call({
    required String projectId,
    required List<String> orderedIds,
  }) =>
      _repository.reorderSessions(projectId: projectId, orderedIds: orderedIds);
}
