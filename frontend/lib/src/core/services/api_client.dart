abstract class ApiClient {
  const ApiClient();

  Future<Map<String, dynamic>> getJson(String path);
  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body);
}

class MockApiClient implements ApiClient {
  const MockApiClient();

  @override
  Future<Map<String, dynamic>> getJson(String path) async {
    return {'path': path, 'status': 'mock'};
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) async {
    return {'path': path, 'status': 'mock', 'body': body};
  }
}

class MoodleApiClient implements ApiClient {
  const MoodleApiClient({required this.baseUrl, required this.token});

  final String baseUrl;
  final String token;

  @override
  Future<Map<String, dynamic>> getJson(String path) async {
    throw UnimplementedError('Wire this to Moodle REST endpoints in production.');
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) async {
    throw UnimplementedError('Wire this to Moodle REST endpoints in production.');
  }
}