import 'package:cofre_de_senhas/services/ssh/gerador_chaves_ssh_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GeradorChavesSSHService service;

  setUp(() {
    service = GeradorChavesSSHService();
  });

  group('gerarChaves', () {
    test('should return ParChavesSSH when successful', () async {
      // Usando 1024 bits para ser mais rápido no teste
      final result = await service.gerarChaves(bits: 1024, comentario: 'test');

      expect(result.isRight(), true,
          reason: result.fold((l) => l.toString(), (r) => ''));
      result.fold(
        (l) => fail('Should be Right: $l'),
        (r) {
          expect(r.publicKey, isNotEmpty);
          expect(r.privateKey, isNotEmpty);
          expect(r.publicKey, contains('ssh-rsa'));
          expect(r.publicKey, contains('test'));
          expect(r.privateKey, contains('BEGIN RSA PRIVATE KEY'));
        },
      );
    });

    test('should return Failure when type is not RSA', () async {
      final result = await service.gerarChaves(tipo: 'DSA');

      expect(result.isLeft(), true);
    });
  });
}
