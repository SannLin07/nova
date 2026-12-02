final class CloudIdentity {
  const CloudIdentity({
    required this.id,
    required this.email,
    required this.verified,
  });
  final String id, email;
  final bool verified;
}

final class CloudBackup {
  const CloudBackup({
    required this.payload,
    required this.revision,
    this.updatedAt,
  });
  final String payload;
  final int revision;
  final DateTime? updatedAt;
}

final class CloudFailure implements Exception {
  const CloudFailure(this.message);
  final String message;
}

abstract interface class CloudAccountRepository {
  Stream<CloudIdentity?> get identities;
  Future<CloudIdentity> signIn(String email, String password);
  Future<CloudIdentity> register(String email, String password);
  Future<void> resetPassword(String email);
  Future<void> sendVerification();
  Future<void> signOut();
  Future<CloudIdentity?> refreshIdentity();
  Future<CloudBackup?> readBackup();
  Future<CloudBackup> writeBackup(
    String payload, {
    required int expectedRevision,
  });
}
