import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/repositories.dart';
import 'api_client.dart';
import 'token_storage.dart';

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    ref.watch(secureStoreProvider),
    // An expired or revoked token sends the user back to the login screen.
    onUnauthorized: () => ref.read(sessionProvider.notifier).expire(),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(secureStoreProvider),
  ),
);

final measurementRepositoryProvider = Provider<MeasurementRepository>(
  (ref) => MeasurementRepository(ref.watch(apiClientProvider)),
);

/// The signed-in user, or null when signed out.
class SessionController extends AsyncNotifier<User?> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<User?> build() async {
    if (!await _repo.hasToken()) return null;
    try {
      return await _repo.me();
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _repo.logout();
        return null;
      }
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    await _repo.login(email, password);
    state = AsyncData(await _repo.me());
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required DateTime birthDate,
    DateTime? pregnancyStart,
  }) async {
    await _repo.register(
      fullName: fullName,
      email: email,
      password: password,
      birthDate: birthDate,
      pregnancyStart: pregnancyStart,
    );
    state = AsyncData(await _repo.me());
  }

  Future<void> updateProfile({
    String? fullName,
    DateTime? pregnancyStart,
  }) async {
    state = AsyncData(
      await _repo.updateProfile(
        fullName: fullName,
        pregnancyStart: pregnancyStart,
      ),
    );
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AsyncData(null);
  }

  void expire() {
    if (state.hasValue && state.value != null) {
      _repo.logout();
      state = const AsyncData(null);
    }
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, User?>(
  SessionController.new,
);

final historyProvider = FutureProvider.autoDispose<MeasurementPage>(
  (ref) => ref.watch(measurementRepositoryProvider).list(),
);

final statsProvider = FutureProvider.autoDispose.family<Stats, int>(
  (ref, days) => ref.watch(measurementRepositoryProvider).stats(days: days),
);

final measurementProvider = FutureProvider.autoDispose.family<Measurement, int>(
  (ref, id) => ref.watch(measurementRepositoryProvider).get(id),
);

/// Call after any write so every screen shows fresh data.
void invalidateMeasurements(WidgetRef ref) {
  ref.invalidate(historyProvider);
  ref.invalidate(statsProvider);
}

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    ref.read(secureStoreProvider).readLocale().then((code) {
      if (code != null) state = Locale(code);
    });
    return null;
  }

  void set(Locale locale) {
    state = locale;
    ref.read(secureStoreProvider).writeLocale(locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
