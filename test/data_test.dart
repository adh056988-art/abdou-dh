import 'package:almakharja_clan/core/models/models.dart';
import 'package:almakharja_clan/data/clan_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('MemberProfile survives JSON round trip', () {
    const MemberProfile profile = MemberProfile(
      name: 'يحيى بن محمد',
      branch: 'فرع تجنينت الشرقي',
      phone: '0550123456',
      role: MemberRole.elder,
    );

    final MemberProfile copy = MemberProfile.fromJson(profile.toJson());

    expect(copy.name, profile.name);
    expect(copy.branch, profile.branch);
    expect(copy.phone, profile.phone);
    expect(copy.role, MemberRole.elder);
  });

  test('seed data is not empty', () {
    expect(ClanData.landmarks, isNotEmpty);
    expect(ClanData.programs, isNotEmpty);
    expect(ClanData.familyTree, isNotEmpty);
    expect(ClanData.heritage, isNotEmpty);
    expect(ClanData.elders, isNotEmpty);
    expect(ClanData.news, isNotEmpty);
  });

  test('landmark map positions stay inside the map', () {
    for (final Landmark item in ClanData.landmarks) {
      expect(item.dx, inInclusiveRange(0, 1), reason: item.name);
      expect(item.dy, inInclusiveRange(0, 1), reason: item.name);
      expect(item.narration, isNotEmpty, reason: item.name);
    }
  });

  test('each family branch lists at least one family', () {
    for (final FamilyBranch branch in ClanData.familyTree) {
      expect(branch.families, isNotEmpty, reason: branch.name);
    }
  });
}
