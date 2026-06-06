abstract class TokenStorageService {
  const TokenStorageService();

  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> clearToken();
}

class InMemoryTokenStorageService implements TokenStorageService {
  InMemoryTokenStorageService();

  String? _token;

  @override
  Future<void> clearToken() async {
    _token = null;
  }

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }
}