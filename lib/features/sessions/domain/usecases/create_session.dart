import '../entities/session.dart';
import '../repositories/session_repository.dart';

class CreateSession {
  const CreateSession(this._repository);

  final SessionRepository _repository;

  Future<Session> call({
    required String projectId,
    String? title,
    String? resumeId,
    bool claudeStarted = false,
    String? accountId,
  }) => _repository.createSession(
    projectId: projectId,
    title: title,
    resumeId: resumeId,
    claudeStarted: claudeStarted,
    accountId: accountId,
  );
}
