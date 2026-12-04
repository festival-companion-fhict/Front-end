import 'dart:convert';

import 'package:defqon_app/data/account.dart';
import 'package:defqon_app/data/squad_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Account.id = 'entra-account-id';
    Account.username = 'visitor@example.com';
    Account.displayName = 'Festival Visitor';
  });

  test(
    'squad membership follows stable MSAL ID when username changes',
    () async {
      await Squad.laad();
      final code = await Squad.maak();

      Account.username = 'visitor@new-domain.com';

      expect(Squad.code, code);
      final prefs = await SharedPreferences.getInstance();
      final squads =
          jsonDecode(prefs.getString('squads')!) as Map<String, dynamic>;
      final member = (squads[code] as List).single as Map<String, dynamic>;
      expect(member['id'], 'entra-account-id');
      expect(member['email'], 'visitor@example.com');
      expect(member['naam'], 'FESTIVAL VISITOR');
    },
  );

  test('existing email-based squad memberships remain recognized', () async {
    SharedPreferences.setMockInitialValues({
      'squads': jsonEncode({
        'ABC-123': [
          {'email': 'visitor@example.com', 'naam': 'VISITOR'},
        ],
      }),
    });

    await Squad.laad();

    expect(Squad.code, 'ABC-123');
  });
}
