import '../core/api_client.dart';
import '../core/token_storage.dart';
import 'models.dart';

class AuthRepository {
  AuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  Future<bool> hasToken() async => (await _store.readToken()) != null;

  Future<void> login(String email, String password) async {
    final res = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    await _store.writeToken(res['access_token'] as String);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required DateTime birthDate,
    DateTime? pregnancyStart,
  }) async {
    await _api.post('/auth/register', {
      'full_name': fullName,
      'email': email,
      'password': password,
      'birth_date': _date(birthDate),
      'pregnancy_start': pregnancyStart == null ? null : _date(pregnancyStart),
    });
    await login(email, password);
  }

  Future<User> me() async => User.fromJson(await _api.get('/users/me'));

  Future<User> updateProfile({
    String? fullName,
    DateTime? pregnancyStart,
  }) async => User.fromJson(
    await _api.put('/users/me', {
      'full_name': ?fullName,
      if (pregnancyStart != null) 'pregnancy_start': _date(pregnancyStart),
    }),
  );

  Future<void> logout() => _store.clearToken();
}

class MeasurementRepository {
  MeasurementRepository(this._api);

  final ApiClient _api;

  Future<Measurement> create(NewMeasurement m) async =>
      Measurement.fromJson(await _api.post('/measurements', m.toJson()));

  Future<MeasurementPage> list({int limit = 50, int offset = 0}) async =>
      MeasurementPage.fromJson(
        await _api.get(
          '/measurements',
          query: {'limit': limit, 'offset': offset},
        ),
      );

  Future<Measurement> get(int id) async =>
      Measurement.fromJson(await _api.get('/measurements/$id'));

  Future<void> delete(int id) => _api.delete('/measurements/$id');

  Future<Stats> stats({int days = 90}) async => Stats.fromJson(
    await _api.get('/measurements/stats', query: {'days': days}),
  );

  Future<ImportResult> import(List<int> bytes, String filename) async =>
      ImportResult.fromJson(
        await _api.upload('/measurements/import', bytes, filename),
      );

  Future<List<int>> pdfReport({int days = 30, String lang = 'en'}) =>
      _api.getBytes('/reports/pdf', query: {'days': days, 'lang': lang});
}

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
