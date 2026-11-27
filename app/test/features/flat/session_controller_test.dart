import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/flat/application/session_controller.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

void main() {
  late MockFlatRepository repo;

  setUpAll(() {
    registerFallbackValue(flatState());
    registerFallbackValue(const UpdateMeRequest());
  });

  setUp(() {
    repo = MockFlatRepository();
    when(() => repo.saveState(any())).thenAnswer((_) async {});
    when(() => repo.forget()).thenAnswer((_) async {});
  });

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [flatRepositoryProvider.overrideWithValue(repo)],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
    return c;
  }

  group('start', () {
    test('no token: not in a flat, no API call', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => false);
      final c = container();
      expect(await c.read(sessionControllerProvider.future), isNull);
      verifyNever(() => repo.fetch());
    });

    test('loads the flat from the API', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(() => repo.cachedState()).thenAnswer((_) async => null);
      when(() => repo.fetch()).thenAnswer((_) async => flatState());
      final c = container();
      final state = await c.read(sessionControllerProvider.future);
      expect(state?.flat.name, 'Sample Street 1');
    });

    test('offline: falls back to the cached state', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(
        () => repo.cachedState(),
      ).thenAnswer((_) async => flatState(name: 'Cached'));
      when(
        () => repo.fetch(),
      ).thenThrow(const ApiException(ApiErrorKind.network));
      final c = container();
      final state = await c.read(sessionControllerProvider.future);
      expect(state?.flat.name, 'Cached');
    });

    test('revoked token: forgets the flat', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(() => repo.cachedState()).thenAnswer((_) async => flatState());
      when(
        () => repo.fetch(),
      ).thenThrow(const ApiException(ApiErrorKind.unauthorized));
      final c = container();
      expect(await c.read(sessionControllerProvider.future), isNull);
      verify(() => repo.forget()).called(1);
    });

    test('update required is not hidden behind the cache', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(() => repo.cachedState()).thenAnswer((_) async => flatState());
      when(
        () => repo.fetch(),
      ).thenThrow(const ApiException(ApiErrorKind.updateRequired));
      final c = container();
      final sub = c.listen(sessionControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await expectLater(
        c.read(sessionControllerProvider.future),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('mutations', () {
    Future<ProviderContainer> signedIn() async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(() => repo.cachedState()).thenAnswer((_) async => null);
      when(() => repo.fetch()).thenAnswer((_) async => flatState());
      final c = container();
      c.listen(sessionControllerProvider, (_, _) {});
      await c.read(sessionControllerProvider.future);
      return c;
    }

    test('rename sends the version it has and stores the result', () async {
      final c = await signedIn();
      final renamed = flatState(name: 'New', version: 2).flat;
      when(
        () => repo.rename('New', version: 1),
      ).thenAnswer((_) async => renamed);
      await c.read(sessionControllerProvider.notifier).renameFlat('New');
      expect(c.read(sessionControllerProvider).value?.flat.version, 2);
      verify(() => repo.saveState(any())).called(1);
    });

    test('a conflict refreshes, then rethrows', () async {
      final c = await signedIn();
      when(
        () => repo.rename(any(), version: any(named: 'version')),
      ).thenThrow(const ApiException(ApiErrorKind.conflict));
      when(
        () => repo.fetch(),
      ).thenAnswer((_) async => flatState(name: 'Theirs', version: 5));
      await expectLater(
        c.read(sessionControllerProvider.notifier).renameFlat('Mine'),
        throwsA(isA<ApiException>()),
      );
      expect(c.read(sessionControllerProvider).value?.flat.name, 'Theirs');
    });

    test('being removed while editing ends the session', () async {
      final c = await signedIn();
      when(
        () => repo.updateMe(any(), version: any(named: 'version')),
      ).thenThrow(const ApiException(ApiErrorKind.unauthorized));
      await expectLater(
        c.read(sessionControllerProvider.notifier).renameMe('X'),
        throwsA(isA<ApiException>()),
      );
      expect(c.read(sessionControllerProvider).value, isNull);
    });

    test('removing a member drops them from the list', () async {
      final c = await signedIn();
      when(() => repo.removeMember('jonas')).thenAnswer((_) async {});
      await c.read(sessionControllerProvider.notifier).removeMember('jonas');
      final ids = c
          .read(sessionControllerProvider)
          .value!
          .members
          .map((m) => m.id);
      expect(ids, ['me']);
    });

    test('leave revokes this device and forgets the flat', () async {
      final c = await signedIn();
      when(() => repo.removeMember('me')).thenAnswer((_) async {});
      await c.read(sessionControllerProvider.notifier).leave();
      expect(c.read(sessionControllerProvider).value, isNull);
      verify(() => repo.forget()).called(1);
    });
  });
}
