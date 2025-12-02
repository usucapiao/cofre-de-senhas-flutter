// test/unit/domain/entities/senha_mestra_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';

void main() {
  group('SenhaMestra Entity Tests', () {
    const hashExemplo = 'a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6';

    test('Deve criar uma nova senha mestra', () {
      // Arrange & Act
      final senhaMestra = SenhaMestra.nova(hashSenha: hashExemplo);

      // Assert
      expect(senhaMestra.hashSenha, equals(hashExemplo));
      expect(senhaMestra.dataCriacao, isNotNull);
      expect(senhaMestra.dataUltimaModificacao, isNull);
      expect(senhaMestra.tentativasFalhas, equals(0));
      expect(senhaMestra.dataUltimoAcesso, isNull);
    });

    test('Deve criar uma senha mestra vazia', () {
      // Arrange & Act
      final senhaMestra = SenhaMestra.vazia();

      // Assert
      expect(senhaMestra.hashSenha, isEmpty);
      expect(senhaMestra.dataCriacao, isNotNull);
    });

    test('Deve validar senha mestra corretamente', () {
      // Arrange
      final senhaValida = SenhaMestra.nova(hashSenha: hashExemplo);
      final senhaInvalida = SenhaMestra.vazia();

      // Act & Assert
      expect(senhaValida.isValida, isTrue);
      expect(senhaInvalida.isValida, isFalse);
    });

    test('Deve registrar acesso bem-sucedido', () {
      // Arrange
      final senha = SenhaMestra.nova(hashSenha: hashExemplo)
          .registrarTentativaFalha()
          .registrarTentativaFalha();

      expect(senha.tentativasFalhas, equals(2));

      // Act
      final senhaComAcesso = senha.registrarAcessoSucesso();

      // Assert
      expect(senhaComAcesso.tentativasFalhas, equals(0));
      expect(senhaComAcesso.dataUltimoAcesso, isNotNull);
    });

    test('Deve registrar tentativas de falha', () {
      // Arrange
      final senha = SenhaMestra.nova(hashSenha: hashExemplo);

      // Act
      final senha1Falha = senha.registrarTentativaFalha();
      final senha2Falhas = senha1Falha.registrarTentativaFalha();
      final senha3Falhas = senha2Falhas.registrarTentativaFalha();

      // Assert
      expect(senha1Falha.tentativasFalhas, equals(1));
      expect(senha2Falhas.tentativasFalhas, equals(2));
      expect(senha3Falhas.tentativasFalhas, equals(3));
    });

    test('Deve bloquear após 5 tentativas falhas', () {
      // Arrange
      var senha = SenhaMestra.nova(hashSenha: hashExemplo);

      // Act
      for (var i = 0; i < 5; i++) {
        senha = senha.registrarTentativaFalha();
      }

      // Assert
      expect(senha.tentativasFalhas, equals(5));
      expect(senha.devBloquear, isTrue);
      expect(senha.tentativasRestantes, equals(0));
    });

    test('Deve calcular tentativas restantes corretamente', () {
      // Arrange
      var senha = SenhaMestra.nova(hashSenha: hashExemplo);

      // Act & Assert
      expect(senha.tentativasRestantes, equals(5));

      senha = senha.registrarTentativaFalha();
      expect(senha.tentativasRestantes, equals(4));

      senha = senha.registrarTentativaFalha();
      expect(senha.tentativasRestantes, equals(3));

      senha = senha.registrarTentativaFalha();
      expect(senha.tentativasRestantes, equals(2));
    });

    test('Deve exibir mensagem de aviso quando restarem poucas tentativas', () {
      // Arrange
      var senha = SenhaMestra.nova(hashSenha: hashExemplo);

      // Com 5 tentativas - sem aviso
      expect(senha.mensagemAviso, isNull);

      // Com 2 tentativas - com aviso
      senha = senha
          .registrarTentativaFalha()
          .registrarTentativaFalha()
          .registrarTentativaFalha();
      expect(senha.mensagemAviso, isNotNull);
      expect(senha.mensagemAviso, contains('2 tentativa(s)'));

      // Com 0 tentativas - bloqueado
      senha = senha.registrarTentativaFalha().registrarTentativaFalha();
      expect(senha.mensagemAviso, contains('bloqueada'));
    });

    test('Deve resetar tentativas falhas', () {
      // Arrange
      var senha = SenhaMestra.nova(hashSenha: hashExemplo)
          .registrarTentativaFalha()
          .registrarTentativaFalha()
          .registrarTentativaFalha();

      expect(senha.tentativasFalhas, equals(3));

      // Act
      senha = senha.resetarTentativasFalhas();

      // Assert
      expect(senha.tentativasFalhas, equals(0));
    });

    test('Deve atualizar hash da senha', () {
      // Arrange
      final senhaOriginal = SenhaMestra.nova(hashSenha: hashExemplo);
      const novoHash = 'z9y8x7w6v5u4t3s2r1q0p9o8n7m6l5k4';

      // Act
      final senhaAtualizada = senhaOriginal.atualizarHash(novoHash);

      // Assert
      expect(senhaAtualizada.hashSenha, equals(novoHash));
      expect(senhaAtualizada.dataUltimaModificacao, isNotNull);
      expect(senhaAtualizada.foiModificada, isTrue);
      expect(senhaAtualizada.tentativasFalhas, equals(0));
    });

    test('Deve verificar se senha foi modificada', () {
      // Arrange
      final senhaNova = SenhaMestra.nova(hashSenha: hashExemplo);
      final senhaModificada = senhaNova.atualizarHash('novoHash123');

      // Act & Assert
      expect(senhaNova.foiModificada, isFalse);
      expect(senhaModificada.foiModificada, isTrue);
    });

    test('Deve verificar se já foi acessada', () {
      // Arrange
      final senhaNaoAcessada = SenhaMestra.nova(hashSenha: hashExemplo);
      final senhaAcessada = senhaNaoAcessada.registrarAcessoSucesso();

      // Act & Assert
      expect(senhaNaoAcessada.jaFoiAcessada, isFalse);
      expect(senhaAcessada.jaFoiAcessada, isTrue);
    });

    test('Deve calcular nível de segurança baseado no tempo', () {
      // Arrange
      final agora = DateTime.now();

      // Senha recente (20 dias) - alta segurança
      final senhaRecente = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: agora.subtract(const Duration(days: 20)),
        dataUltimaModificacao: agora.subtract(const Duration(days: 20)),
      );

      // Senha média (45 dias) - média segurança
      final senhaMedia = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: agora.subtract(const Duration(days: 45)),
        dataUltimaModificacao: agora.subtract(const Duration(days: 45)),
      );

      // Senha antiga (100 dias) - baixa segurança
      final senhaAntiga = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: agora.subtract(const Duration(days: 100)),
        dataUltimaModificacao: agora.subtract(const Duration(days: 100)),
      );

      // Act & Assert
      expect(senhaRecente.nivelSeguranca, equals('alta'));
      expect(senhaMedia.nivelSeguranca, equals('média'));
      expect(senhaAntiga.nivelSeguranca, equals('baixa'));
    });

    test('Deve recomendar troca de senha após 90 dias', () {
      // Arrange
      final agora = DateTime.now();

      final senhaRecente = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: agora.subtract(const Duration(days: 30)),
      );

      final senhaAntiga = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: agora.subtract(const Duration(days: 100)),
      );

      // Act & Assert
      expect(senhaRecente.deveSerTrocada, isFalse);
      expect(senhaAntiga.deveSerTrocada, isTrue);
    });

    test('Deve comparar senhas mestras por valor', () {
      // Arrange
      final senha1 = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: DateTime(2024, 1, 1),
        tentativasFalhas: 0,
      );

      final senha2 = SenhaMestra(
        hashSenha: hashExemplo,
        dataCriacao: DateTime(2024, 1, 1),
        tentativasFalhas: 0,
      );

      final senha3 = senha1.registrarTentativaFalha();

      // Act & Assert
      expect(senha1, equals(senha2));
      expect(senha1, isNot(equals(senha3)));
    });

    test('Não deve expor hash completo no toString', () {
      // Arrange
      final senha = SenhaMestra.nova(hashSenha: hashExemplo);

      // Act
      final stringRepresentation = senha.toString();
      final safeRepresentation = senha.toStringSafe();

      // Assert
      expect(stringRepresentation, isNot(contains(hashExemplo)));
      expect(stringRepresentation, contains('[PROTEGIDO]'));
      expect(safeRepresentation, isNot(contains(hashExemplo)));
    });
  });
}