import 'package:flatzhare/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const loading = AsyncLoading<Object?>();
  const outside = AsyncData<Object?>(null);
  const inside = AsyncData<Object?>('state');

  String? go(AsyncValue<Object?> s, String location) =>
      redirectFor(s, Uri.parse(location));

  group('while loading', () {
    test('everything waits on the splash, remembering the target', () {
      expect(go(loading, '/todos'), '/splash?from=%2Ftodos');
      expect(go(loading, '/join/a-b-c-d'), '/splash?from=%2Fjoin%2Fa-b-c-d');
      expect(go(loading, '/splash'), isNull);
    });

    test('an invite code after the # stays out of the query', () {
      final splash = go(loading, '/join#tulip-otter-mango-crane')!;
      expect(splash, '/splash?from=%2Fjoin#tulip-otter-mango-crane');
      expect(go(outside, splash), '/join#tulip-otter-mango-crane');
      expect(go(inside, splash), '/todos');
    });

    test('a failed load with nothing cached stays on the splash', () {
      final failed = AsyncError<Object?>(
        Exception('offline'),
        StackTrace.empty,
      );
      expect(go(failed, '/splash'), isNull);
      expect(go(failed, '/money'), startsWith('/splash'));
    });
  });

  group('not in a flat', () {
    test('only onboarding routes are allowed', () {
      expect(go(outside, '/welcome'), isNull);
      expect(go(outside, '/welcome/create'), isNull);
      expect(go(outside, '/join'), isNull);
      expect(go(outside, '/join/tulip-otter-mango-crane'), isNull);
      expect(go(outside, '/todos'), '/welcome');
      expect(go(outside, '/settings'), '/welcome');
    });

    test('an invite link survives the splash', () {
      expect(
        go(outside, '/splash?from=%2Fjoin%2Ftulip-otter-mango-crane'),
        '/join/tulip-otter-mango-crane',
      );
      expect(go(outside, '/splash'), '/welcome');
      expect(go(outside, '/splash?from=%2Finfo'), '/welcome');
    });
  });

  group('in a flat', () {
    test('onboarding routes lead into the app', () {
      expect(go(inside, '/welcome'), '/todos');
      expect(go(inside, '/join/tulip-otter-mango-crane'), '/todos');
      expect(go(inside, '/splash'), '/todos');
      expect(go(inside, '/splash?from=%2Fmoney'), '/money');
    });

    test('creating a flat shows the invite first', () {
      expect(go(inside, '/welcome/create'), '/invite?welcome=1');
    });

    test('app routes are allowed', () {
      for (final path in [
        '/todos',
        '/cleaning',
        '/money',
        '/info',
        '/settings',
        '/invite',
      ]) {
        expect(go(inside, path), isNull, reason: path);
      }
    });
  });
}
