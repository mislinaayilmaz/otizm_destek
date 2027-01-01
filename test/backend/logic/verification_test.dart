import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/logic/verification_code.dart';

import '../../support/texts.dart';

void main() {
  group('doğrulama kodu', () {
    late DateTime now;
    late VerificationCodeIssuer codes;

    setUp(() {
      now = DateTime(2026, 11, 5, 10);
      codes = VerificationCodeIssuer(clock: () => now);
    });

    test('6 haneli kod üretir; doğru kod bir kez kullanılır', () {
      final issued = codes.issue('a@b.com')!;
      expect(issued.code, matches(RegExp(r'^\d{6}$')));
      expect(codes.check(issued.id, issued.code), CodeCheck.ok);
      expect(
        codes.check(issued.id, issued.code),
        CodeCheck.unknown,
        reason: 'tek kullanımlık',
      );
      expect(codes.destinationOf(issued.id), 'a@b.com');
    });

    test('5 yanlış denemeden sonra kod kilitlenir', () {
      final issued = codes.issue('a@b.com')!;
      final wrong = issued.code == '000000' ? '111111' : '000000';
      for (var i = 0; i < VerificationCodePolicy.maxAttempts - 1; i++) {
        expect(codes.check(issued.id, wrong), CodeCheck.wrong);
      }
      expect(codes.check(issued.id, wrong), CodeCheck.locked);
      expect(
        codes.check(issued.id, issued.code),
        CodeCheck.locked,
        reason: 'doğru kod da artık geçmez',
      );
    });

    test('10 dakika sonra kodun süresi dolar', () {
      final issued = codes.issue('a@b.com')!;
      now = now.add(const Duration(minutes: 11));
      expect(codes.check(issued.id, issued.code), CodeCheck.expired);
    });

    test('aynı adrese 60 saniye dolmadan yeni kod gönderilmez', () {
      expect(codes.issue('a@b.com'), isNotNull);
      now = now.add(const Duration(seconds: 30));
      expect(codes.issue('a@b.com'), isNull);
      expect(codes.issue('baska@b.com'), isNotNull);
      now = now.add(const Duration(seconds: 31));
      expect(codes.issue('a@b.com'), isNotNull);
    });
  });

  group('kimlik bilgisi kuralları', () {
    test('Türkiye cep telefonu farklı yazımlardan E.164 biçimine çevrilir', () {
      for (final input in [
        '0555 123 45 67',
        '555 123 4567',
        '+90 555 123 45 67',
        '(0555) 123-45-67',
      ]) {
        expect(
          CredentialRules.normalizeTrPhone(input),
          '+905551234567',
          reason: input,
        );
      }
      expect(
        CredentialRules.normalizeTrPhone('0212 123 45 67'),
        isNull,
        reason: 'sabit hat',
      );
      expect(CredentialRules.normalizeTrPhone('123'), isNull);
    });

    test('adres ekranda maskelenir', () {
      expect(CredentialRules.mask('+905551234567'), '+90 5•• ••• •• 67');
      expect(CredentialRules.mask('ebeveyn@example.com'), 'e•••••n@example.com');
    });

    test('şifre en az 8 karakter, harf ve rakam içerir', () {
      expect(CredentialRules.passwordProblem('123456', turkish), isNotNull);
      expect(CredentialRules.passwordProblem('abcdefgh', turkish), isNotNull);
      expect(CredentialRules.passwordProblem('12345678', turkish), isNotNull);
      expect(CredentialRules.passwordProblem('yeniSifre1', turkish), isNull);
    });
  });

  test('"E-posta veya telefon" alanına yazılan ayırt edilir', () {
    const expected = {
      'demo@otizm.app': CodeChannel.email,
      ' 5551234567@otizm.app ': CodeChannel.email,
      '0555 123 45 67': CodeChannel.phone,
      '+90 (555) 123-45-67': CodeChannel.phone,
      '0555 123': null,
      'ali5551234567': null,
      '': null,
    };
    expected.forEach((input, channel) {
      expect(CredentialRules.channelOf(input), channel, reason: input);
    });
  });
}
