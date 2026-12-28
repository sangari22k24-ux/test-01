import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sanctuary/models/routine_item.dart';
import 'package:sleep_sanctuary/models/screen_time_settings.dart';
import 'package:sleep_sanctuary/models/sleep_entry.dart';
import 'package:sleep_sanctuary/services/auth_service.dart';
import 'package:sleep_sanctuary/services/tips_engine_service.dart';

void main() {
  group('AuthService validation and password hashing', () {
    test('validates name, email, password, and confirmation', () {
      expect(AuthService.validateName(''), isNotNull);
      expect(AuthService.validateName('A'), isNotNull);
      expect(AuthService.validateName('Maya'), isNull);

      expect(AuthService.validateEmail('not-an-email'), isNotNull);
      expect(AuthService.validateEmail('maya@example.com'), isNull);

      expect(AuthService.validatePassword('123'), isNotNull);
      expect(AuthService.validatePassword('quietnight'), isNull);

      expect(
        AuthService.validateConfirmPassword('wrong', 'quietnight'),
        isNotNull,
      );
      expect(
        AuthService.validateConfirmPassword('quietnight', 'quietnight'),
        isNull,
      );
    });

    test('salted hash verifies matching password and rejects wrong password', () {
      final salt = AuthService.generateSalt();
      final hash = AuthService.hashPassword('samplePass123', salt);

      expect(hash, isNot('samplePass123'));
      expect(
        AuthService.verifyPassword(
          password: 'samplePass123',
          salt: salt,
          expectedHash: hash,
        ),
        isTrue,
      );
      expect(
        AuthService.verifyPassword(
          password: 'wrongPassword',
          salt: salt,
          expectedHash: hash,
        ),
        isFalse,
      );
    });
  });

  group('TipsEngineService personalization', () {
    test('prioritises tips grounded in diary awakenings and disabled reminders', () {
      final entries = [
        SleepEntry(
          date: DateTime(2026, 12, 27),
          bedtimeHour: 23,
          bedtimeMinute: 45,
          wakeHour: 5,
          wakeMinute: 30,
          durationMinutes: 345,
          qualityRating: 2,
          mood: 'Anxious',
          nightAwakenings: 3,
          notes: 'Woke up repeatedly',
          createdAt: DateTime(2026, 12, 27),
        ),
      ];

      final tips = TipsEngineService.generatePersonalizedTips(
        entries: entries,
        routineItems: RoutineItem.defaultItems(),
        targetDurationMinutes: 480,
        screenTimeSettings: const ScreenTimeSettings(enabled: false),
        bookmarkedIds: const {'breathing_478'},
        now: DateTime(2026, 12, 28),
      );

      final screenTip = tips.firstWhere((t) => t.id == 'avoid_screens');
      expect(screenTip.isPersonalized, isTrue);

      final awakeTip = tips.firstWhere((t) => t.id == 'quiet_space');
      expect(awakeTip.isPersonalized, isTrue);
      expect(awakeTip.personalizedReason, contains('awakenings'));

      final breathingTip = tips.firstWhere((t) => t.id == 'breathing_478');
      expect(breathingTip.isBookmarked, isTrue);
    });
  });
}
