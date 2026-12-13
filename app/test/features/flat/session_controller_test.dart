import 'dart:async';

import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/router/app_router.dart';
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
    registerFallbackValue(const UpdateMemberRequest());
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
      expect(state?.flat.name, 'Sunny Side');
    });

    test('offline: stays on the cached state', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(
        () => repo.cachedState(),
      ).thenAnswer((_) async => flatState(name: 'Cached'));
      when(
        () => repo.fetch(),
      ).thenThrow(const ApiException(ApiErrorKind.network));
      final c = container();
      final sub = c.listen(sessionControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final state = await c.read(sessionControllerProvider.future);
      expect(state?.flat.name, 'Cached');
      await pumpEventQueue();
      expect(c.read(sessionControllerProvider).value?.flat.name, 'Cached');
    });

    test('with a cache: shows it at once, then the API state', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(
        () => repo.cachedState(),
      ).thenAnswer((_) async => flatState(name: 'Cached'));
      final answer = Completer<FlatState>();
      when(() => repo.fetch()).thenAnswer((_) => answer.future);
      final c = container();
      final sub = c.listen(sessionControllerProvider, (_, _) {});
      addTearDown(sub.close);
      // The API hasn't answered yet, the cached flat is there anyway.
      final state = await c.read(sessionControllerProvider.future);
      expect(state?.flat.name, 'Cached');
      answer.complete(flatState(name: 'Fresh'));
      await pumpEventQueue();
      expect(c.read(sessionControllerProvider).value?.flat.name, 'Fresh');
    });

    test('revoked token: forgets the flat', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(() => repo.cachedState()).thenAnswer((_) async => null);
      when(
        () => repo.fetch(),
      ).thenThrow(const ApiException(ApiErrorKind.unauthorized));
      final c = container();
      expect(await c.read(sessionControllerProvider.future), isNull);
      verify(() => repo.forget()).called(1);
    });

    test('revoked token behind the cache: forgets the flat', () async {
      when(() => repo.hasSession()).thenAnswer((_) async => true);
      when(() => repo.cachedState()).thenAnswer((_) async => flatState());
      when(
        () => repo.fetch(),
      ).thenThrow(const ApiException(ApiErrorKind.unauthorized));
      final c = container();
      final sub = c.listen(sessionControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await c.read(sessionControllerProvider.future);
      await pumpEventQueue();
      expect(c.read(sessionControllerProvider).value, isNull);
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
      await c.read(sessionControllerProvider.future);
      await pumpEventQueue();
      final state = c.read(sessionControllerProvider);
      expect(state.error, isA<ApiException>());
      // The router stops at the splash, which shows the update hint.
      expect(redirectFor(state, Uri.parse('/todos')), startsWith('/splash'));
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

    test('renaming me sends my version and stores the result', () async {
      final c = await signedIn();
      final renamed = member('me', 'Anna M.', version: 2);
      when(
        () => repo.updateMember(
          'me',
          const UpdateMemberRequest(name: 'Anna M.'),
          version: 1,
        ),
      ).thenAnswer((_) async => renamed);
      await c.read(sessionControllerProvider.notifier).renameMe('Anna M.');
      final me = c.read(sessionControllerProvider).value!.members.first;
      expect((me.name, me.version), ('Anna M.', 2));
      verify(() => repo.saveState(any())).called(1);
    });

    test('adding a flatmate appends them, not joined yet', () async {
      final c = await signedIn();
      when(
        () => repo.addMember('Mia'),
      ).thenAnswer((_) async => member('mia', 'Mia', joined: false));
      await c.read(sessionControllerProvider.notifier).addMember('Mia');
      final members = c.read(sessionControllerProvider).value!.members;
      expect(members.last.name, 'Mia');
      expect(members.last.joined, isFalse);
      verify(() => repo.saveState(any())).called(1);
    });

    test('pausing another member updates that member', () async {
      final c = await signedIn();
      final away = member(
        'jonas',
        'Jonas',
        version: 2,
      ).copyWith(status: MemberStatus.away, awayUntil: '2026-12-24');
      when(
        () => repo.updateMember(
          'jonas',
          const UpdateMemberRequest(
            status: MemberStatus.away,
            awayUntil: '2026-12-24',
          ),
          version: 1,
        ),
      ).thenAnswer((_) async => away);
      await c
          .read(sessionControllerProvider.notifier)
          .setAway('jonas', until: '2026-12-24');
      final jonas = c
          .read(sessionControllerProvider)
          .value!
          .members
          .firstWhere((m) => m.id == 'jonas');
      expect(
        (jonas.status, jonas.awayUntil),
        (MemberStatus.away, '2026-12-24'),
      );
    });

    test('a conflict refreshes, then rethrows', () async {
      final c = await signedIn();
      when(
        () => repo.updateMember(any(), any(), version: any(named: 'version')),
      ).thenThrow(const ApiException(ApiErrorKind.conflict));
      when(() => repo.fetch()).thenAnswer((_) async => flatState(version: 5));
      await expectLater(
        c.read(sessionControllerProvider.notifier).renameMe('Mine'),
        throwsA(isA<ApiException>()),
      );
      expect(c.read(sessionControllerProvider).value?.flat.version, 5);
    });

    test('being removed while editing ends the session', () async {
      final c = await signedIn();
      when(
        () => repo.updateMember(any(), any(), version: any(named: 'version')),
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

    test('sign out keeps the member and forgets the flat here', () async {
      final c = await signedIn();
      when(() => repo.signOut()).thenAnswer((_) async {});
      await c.read(sessionControllerProvider.notifier).signOut();
      expect(c.read(sessionControllerProvider).value, isNull);
      verify(() => repo.signOut()).called(1);
      verifyNever(() => repo.removeMember(any()));
      verify(() => repo.forget()).called(1);
    });

    test('sign out of an expired session still forgets the flat', () async {
      final c = await signedIn();
      when(
        () => repo.signOut(),
      ).thenThrow(const ApiException(ApiErrorKind.unauthorized));
      await c.read(sessionControllerProvider.notifier).signOut();
      expect(c.read(sessionControllerProvider).value, isNull);
      verify(() => repo.forget()).called(1);
    });

    test('leave removes the member and forgets the flat', () async {
      final c = await signedIn();
      when(() => repo.removeMember('me')).thenAnswer((_) async {});
      await c.read(sessionControllerProvider.notifier).leave();
      expect(c.read(sessionControllerProvider).value, isNull);
      verify(() => repo.forget()).called(1);
    });
  });
}
