import 'package:flatzhare/core/api/api_server.dart';
import 'package:flatzhare/core/config/app_config.dart';
import 'package:flatzhare/core/storage/session_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiServer.normalize', () {
    test('adds https and /v1', () {
      expect(
        ApiServer.normalize(' flat.example.com/api/ '),
        'https://flat.example.com/api/v1',
      );
      expect(
        ApiServer.normalize('https://flat.example.com'),
        'https://flat.example.com/v1',
      );
      expect(
        ApiServer.normalize('https://flat.example.com/v1?x=1#y'),
        'https://flat.example.com/v1',
      );
    });

    test('allows http only on this machine (and in the dev flavor)', () {
      expect(
        ApiServer.normalize('http://127.0.0.1:8091'),
        'http://127.0.0.1:8091/v1',
      );
      expect(
        ApiServer.normalize('http://10.0.2.2:8080/v1'),
        'http://10.0.2.2:8080/v1',
      );
      // Tests run with the dev flavor, which allows any http address.
      expect(AppConfig.isDev, isTrue);
      expect(ApiServer.normalize('ftp://flat.example.com'), isNull);
    });

    test('rejects what is no address', () {
      expect(ApiServer.normalize(''), isNull);
      expect(ApiServer.normalize('   '), isNull);
      expect(ApiServer.normalize('https://'), isNull);
      expect(ApiServer.normalize('https://me:pw@flat.example.com'), isNull);
    });
  });

  test('label leaves out the scheme and /v1', () {
    expect(
      ApiServer.label('https://flat.example.com/api/v1'),
      'flat.example.com/api',
    );
    expect(ApiServer.label('http://127.0.0.1:8091/v1'), '127.0.0.1:8091');
  });

  test('the invite link names a self-hosted server, never the default', () {
    const web = 'https://ueen.github.io/flatzhare/';
    expect(AppConfig.joinLink(web, 'a-b-c-d'), '${web}join#a-b-c-d');
    expect(
      AppConfig.joinLink(web, 'a-b-c-d', server: AppConfig.apiBaseUrl),
      '${web}join#a-b-c-d',
    );
    final link = Uri.parse(
      AppConfig.joinLink(
        web,
        'a-b-c-d',
        server: 'https://flat.example.com/api/v1',
      ),
    );
    expect(link.path, '/flatzhare/join');
    expect(link.queryParameters['server'], 'https://flat.example.com/api/v1');
    // The code stays after the #, out of reach of any server.
    expect(link.fragment, 'a-b-c-d');
  });

  test('a pasted invite link gives its code and server back', () {
    const web = 'https://ueen.github.io/flatzhare/';
    final self = AppConfig.joinLink(
      web,
      'tulip-otter-mango-crane',
      server: 'https://flat.example.com/api/v1',
    );
    expect(AppConfig.parseInviteLink(self), (
      code: 'tulip-otter-mango-crane',
      server: 'https://flat.example.com/api/v1',
    ));
    // The whole shared message, and the default server.
    expect(
      AppConfig.parseInviteLink(
        'Join our flat with the code a-b-c-d or this link ${web}join#a-b-c-d',
      ),
      (code: 'a-b-c-d', server: null),
    );
    // Older links carry the code in the path.
    expect(AppConfig.parseInviteLink('https://flat.example.com/join/a-b-c-d'), (
      code: 'a-b-c-d',
      server: null,
    ));
    expect(AppConfig.parseInviteLink('tulip otter mango crane'), isNull);
    expect(AppConfig.parseInviteLink('${web}join'), isNull);
  });

  group('SessionStorage server', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('is kept until the session is cleared', () async {
      final storage = SessionStorage();
      expect(await storage.readServer(), isNull);
      await storage.saveServer('https://flat.example.com/v1');
      expect(
        await SessionStorage().readServer(),
        'https://flat.example.com/v1',
      );
      await storage.clear();
      expect(await storage.readServer(), isNull);
      expect(await SessionStorage().readServer(), isNull);
    });
  });
}
