// test/unit/domain/entities/credencial_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';

void main() {
  group('Credencial Entity Tests', () {
    test('Deve criar uma nova credencial com factory constructor', () {
      // Arrange & Act
      final credencial = Credencial.nova(
        nome: 'Gmail',
        login: 'usuario@gmail.com',
        email: 'usuario@gmail.com',
        senha: 'senha123',
        notas: 'Minha conta principal',
      );

      // Assert
      expect(credencial.id, isNotEmpty);
      expect(credencial.nome, equals('Gmail'));
      expect(credencial.login, equals('usuario@gmail.com'));
      expect(credencial.email, equals('usuario@gmail.com'));
      expect(credencial.senha, equals('senha123'));
      expect(credencial.notas, equals('Minha conta principal'));
      expect(credencial.dataCriacao, isNotNull);
      expect(credencial.dataModificacao, isNotNull);
    });

    test('Deve criar uma credencial vazia', () {
      // Arrange & Act
      final credencial = Credencial.vazia();

      // Assert
      expect(credencial.id, isEmpty);
      expect(credencial.nome, isEmpty);
      expect(credencial.login, isEmpty);
      expect(credencial.email, isEmpty);
      expect(credencial.senha, isEmpty);
      expect(credencial.notas, isEmpty);
    });

    test('Deve validar credencial corretamente', () {
      // Arrange
      final credencialValida = Credencial.nova(
        nome: 'Gmail',
        login: 'usuario@gmail.com',
        email: 'usuario@gmail.com',
        senha: 'senha123',
      );

      final credencialInvalida = Credencial.vazia();

      // Act & Assert
      expect(credencialValida.isValida, isTrue);
      expect(credencialInvalida.isValida, isFalse);
    });

    test('Deve criar cópia com campos atualizados', () {
      // Arrange
      final original = Credencial.nova(
        nome: 'Gmail',
        login: 'usuario@gmail.com',
        email: 'usuario@gmail.com',
        senha: 'senha123',
      );

      // Act
      final copia = original.copyWith(
        nome: 'Gmail Pessoal',
        senha: 'novaSenha456',
      );

      // Assert
      expect(copia.id, equals(original.id));
      expect(copia.nome, equals('Gmail Pessoal'));
      expect(copia.senha, equals('novaSenha456'));
      expect(copia.login, equals(original.login));
      expect(copia.dataModificacao.isAfter(original.dataModificacao), isTrue);
    });

    test('Deve buscar credencial por termo', () {
      // Arrange
      final credencial = Credencial.nova(
        nome: 'Banco do Brasil',
        login: '12345678900',
        email: 'usuario@bb.com.br',
        senha: 'senha123',
      );

      // Act & Assert
      expect(credencial.correspondeAoBusca('banco'), isTrue);
      expect(credencial.correspondeAoBusca('BRASIL'), isTrue);
      expect(credencial.correspondeAoBusca('123'), isTrue);
      expect(credencial.correspondeAoBusca('bb.com'), isTrue);
      expect(credencial.correspondeAoBusca('inexistente'), isFalse);
    });

    test('Deve comparar credenciais por valor', () {
      // Arrange
      final credencial1 = Credencial(
        id: '1',
        nome: 'Gmail',
        login: 'user@gmail.com',
        email: 'user@gmail.com',
        senha: 'senha123',
        notas: '',
        dataCriacao: DateTime(2024, 1, 1),
        dataModificacao: DateTime(2024, 1, 1),
      );

      final credencial2 = Credencial(
        id: '1',
        nome: 'Gmail',
        login: 'user@gmail.com',
        email: 'user@gmail.com',
        senha: 'senha123',
        notas: '',
        dataCriacao: DateTime(2024, 1, 1),
        dataModificacao: DateTime(2024, 1, 1),
      );

      final credencial3 = credencial1.copyWith(nome: 'Gmail Pessoal');

      // Act & Assert
      expect(credencial1, equals(credencial2));
      expect(credencial1, isNot(equals(credencial3)));
    });

    test('Deve verificar se credencial foi modificada', () {
      // Arrange
      final agora = DateTime.now();
      final credencial = Credencial(
        id: '1',
        nome: 'Gmail',
        login: 'user@gmail.com',
        email: 'user@gmail.com',
        senha: 'senha123',
        notas: '',
        dataCriacao: agora.subtract(const Duration(days: 1)),
        dataModificacao: agora,
      );

      // Act & Assert
      expect(credencial.foiModificada, isTrue);
    });
  });
}
