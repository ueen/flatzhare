import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockFlatRepository extends Mock implements FlatRepository {}

final _t = DateTime.utc(2026, 11, 27);

Member member(String id, String name, {int version = 1}) => Member(
  id: id,
  name: name,
  status: MemberStatus.present,
  awayFrom: null,
  awayUntil: null,
  joinedAt: _t,
  updatedAt: _t,
  version: version,
);

FlatState flatState({String name = 'Sample Street 1', int version = 1}) =>
    FlatState(
      meId: 'me',
      flat: Flat(
        id: 'flat',
        name: name,
        code: 'tulip-otter-maple-crane',
        joinUrl: 'https://flatzhare.test/join/tulip-otter-maple-crane',
        createdAt: _t,
        updatedAt: _t,
        version: version,
      ),
      members: [member('me', 'Anna'), member('jonas', 'Jonas')],
    );
