import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/services/account_profile_service.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/core/services/supabase_backend_configuration.dart';

void main() {
  group('student account password policy', () {
    test('requires at least twelve characters', () {
      expect(SupabaseAuthService.validatePassword('Aa1!short'), isNotNull);
    });

    test('requires mixed case, a number, and a symbol', () {
      expect(SupabaseAuthService.validatePassword('abcdefghijkl1!'), isNotNull);
      expect(SupabaseAuthService.validatePassword('ABCDEFGHIJKL1!'), isNotNull);
      expect(SupabaseAuthService.validatePassword('Abcdefghijkl!'), isNotNull);
      expect(SupabaseAuthService.validatePassword('Abcdefghijkl1'), isNotNull);
    });

    test('accepts a strong twelve character password', () {
      expect(SupabaseAuthService.validatePassword('CampusPass12!'), isNull);
    });

    test('allows only valid KIOT college email addresses', () {
      expect(SupabaseAuthService.validateEmail('student@kiot.ac.in'), isNull);
      expect(
        SupabaseAuthService.validateEmail(' Student+orders@KIOT.AC.IN '),
        isNull,
      );
      expect(
        SupabaseAuthService.normalizeEmail(' Student@KIOT.AC.IN '),
        'student@kiot.ac.in',
      );
      for (final email in [
        'not-an-email',
        'student@gmail.com',
        'student@yahoo.com',
        'student@outlook.com',
        'student@kiot.ac.in.example.org',
        'student@sub.kiot.ac.in',
        '.student@kiot.ac.in',
        'student..name@kiot.ac.in',
        'student @kiot.ac.in',
        'student@@kiot.ac.in',
      ]) {
        expect(
          SupabaseAuthService.validateEmail(email),
          isNotNull,
          reason: email,
        );
      }
    });

    test(
      'validates backend build configuration without exposing credentials',
      () {
        expect(
          const SupabaseBackendConfiguration(
            url: '',
            anonKey: '',
          ).validationMessage,
          contains('SUPABASE_URL and SUPABASE_ANON_KEY'),
        );
        expect(
          const SupabaseBackendConfiguration(
            url: 'https://campus.supabase.co',
            anonKey: '',
          ).validationMessage,
          contains('SUPABASE_ANON_KEY is missing'),
        );
        expect(
          const SupabaseBackendConfiguration(
            url: 'http://campus.example',
            anonKey: 'xxxxxxxxxxxxxxxxxxxxxxxx',
          ).validationMessage,
          contains('must use HTTPS'),
        );
        expect(
          const SupabaseBackendConfiguration(
            url: 'http://10.0.2.2:54321',
            anonKey: 'xxxxxxxxxxxxxxxxxxxxxxxx',
          ).validationMessage,
          isNull,
        );
      },
    );

    test(
      'invalid signup email is rejected before backend availability is checked',
      () async {
        final service = SupabaseAuthService();
        addTearDown(service.dispose);
        await expectLater(
          service.signUpStudent(
            fullName: 'Campus Student',
            email: 'person@example.com',
            password: 'CampusPass12!',
          ),
          throwsA(
            isA<ArgumentError>().having(
              (error) => error.message,
              'message',
              contains('@kiot.ac.in'),
            ),
          ),
        );
      },
    );

    test(
      'missing backend configuration is surfaced for valid signup input',
      () async {
        final previous = SupabaseBackendRuntime.status;
        SupabaseBackendRuntime.status = SupabaseBackendStatus.fromConfiguration(
          const SupabaseBackendConfiguration(url: '', anonKey: ''),
        );
        final service = SupabaseAuthService();
        addTearDown(() {
          service.dispose();
          SupabaseBackendRuntime.status = previous;
        });
        await expectLater(
          service.signUpStudent(
            fullName: 'Campus Student',
            email: 'student@kiot.ac.in',
            password: 'CampusPass12!',
          ),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('SUPABASE_URL'),
            ),
          ),
        );
      },
    );

    test('duplicate signup errors offer sign in and password recovery', () {
      expect(
        SupabaseAuthService.signUpErrorMessage(
          Exception('User already registered'),
        ),
        contains('Sign in or use password recovery'),
      );
    });

    test('distinguishes invalid credentials from network failure', () {
      expect(
        SupabaseAuthService.signInErrorMessage(
          Exception('Invalid login credentials'),
        ),
        contains('Email or password is incorrect'),
      );
      expect(
        SupabaseAuthService.signInErrorMessage(
          Exception('SocketException: failed host lookup'),
        ),
        contains('Network connection failed'),
      );
      expect(
        SupabaseAuthService.signInErrorMessage(
          StateError('Backend unavailable'),
        ),
        'Backend unavailable',
      );
    });
  });

  group('profile input policy', () {
    test('requires a non-empty full name', () {
      expect(AccountProfileService.validateFullName('  '), isNotNull);
      expect(AccountProfileService.validateFullName('A'), isNotNull);
      expect(AccountProfileService.validateFullName('Chandra Prakash'), isNull);
    });

    test(
      'accepts an empty optional phone and validates supplied phone numbers',
      () {
        expect(AccountProfileService.validatePhoneNumber(''), isNull);
        expect(
          AccountProfileService.validatePhoneNumber('+91 98765 43210'),
          isNull,
        );
        expect(AccountProfileService.validatePhoneNumber('12'), isNotNull);
        expect(
          AccountProfileService.validatePhoneNumber('abc9876543210'),
          isNotNull,
        );
      },
    );
  });
}
