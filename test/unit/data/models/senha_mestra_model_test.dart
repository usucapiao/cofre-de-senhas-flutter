// test/unit/data/models/senha_mestra_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:cofre_de_senhas/data/models/senha_mestra_model.dart';
import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';

void main() {
  group('SenhaMestraModel', () {
    final dataTest = DateTime(2024, 1, 1, 10, 0, 0);
    const hashTest =
        'a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0e1f2';

    final senhaMestraModel = SenhaMestraModel(
      hashSenha: hashTest,
      dataCriacao: dataTest,
      dataUltimaModificacao: null,
      tentativasFalhas: 0,
      dataUltimoAcesso: null,
    );

    group('fromEntity', () {
      test('Deve criar SenhaMestraModel a partir de SenhaMestra', () {
        // Arrange
        final senhaMestra = SenhaMestra.nova(hashSenha: hashTest);

        // Act
        final model = SenhaMestraModel.fromEntity(senhaMestra);

        // Assert
        expect(model.hashSenha, equals(senhaMestra.hashSenha));
        expect(model.dataCriacao, equals(senhaMestra.dataCriacao));
        expect(model.tentativasFalhas, equals(0));
      });
    });

    group('fromMap', () {
      test('Deve criar SenhaMestraModel a partir de Map válido', () {
        // Arrange
        final map = {
          'hash_senha': hashTest,
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_ultima_modificacao': null,
          'tentativas_falhas': 0,
          'data_ultimo_acesso': null,
        };

        // Act
        final model = SenhaMestraModel.fromMap(map);

        // Assert
        expect(model.hashSenha, equals(hashTest));
        expect(model.tentativasFalhas, equals(0));
        expect(model.dataUltimaModificacao, isNull);
        expect(model.dataUltimoAcesso, isNull);
      });

      test('Deve tratar valores nulos com segurança', () {
        // Arrange
        final map = {
          'hash_senha': hashTest,
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_ultima_modificacao': null,
          'tentativas_falhas': null,
          'data_ultimo_acesso': null,
        };

        // Act
        final model = SenhaMestraModel.fromMap(map);

        // Assert
        expect(model.tentativasFalhas, equals(0));
        expect(model.dataUltimaModificacao, isNull);
      });

      test('Deve tratar data inválida retornando null', () {
        // Arrange
        final map = {
          'hash_senha': hashTest,
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_ultima_modificacao': 'data_invalida',
          'tentativas_falhas': 0,
          'data_ultimo_acesso': 'data_invalida',
        };

        // Act
        final model = SenhaMestraModel.fromMap(map);

        // Assert
        expect(model.dataUltimaModificacao, isNull);
        expect(model.dataUltimoAcesso, isNull);
      });

      test('Deve converter tentativas_falhas de String para int', () {
        // Arrange
        final map = {
          'hash_senha': hashTest,
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_ultima_modificacao': null,
          'tentativas_falhas': '3',
          'data_ultimo_acesso': null,
        };

        // Act
        final model = SenhaMestraModel.fromMap(map);

        // Assert
        expect(model.tentativasFalhas, equals(3));
      });
    });

    group('toMap', () {
      test('Deve converter SenhaMestraModel para Map', () {
        // Act
        final map = senhaMestraModel.toMap();

        // Assert
        expect(map['hash_senha'], equals(hashTest));
        expect(map['data_criacao'], isA<String>());
        expect(map['data_ultima_modificacao'], isNull);
        expect(map['tentativas_falhas'], equals(0));
        expect(map['data_ultimo_acesso'], isNull);
      });

      test('Deve incluir datas não nulas no Map', () {
        // Arrange
        final dataModificacao = DateTime(2024, 1, 15);
        final dataAcesso = DateTime(2024, 1, 20);
        final model = senhaMestraModel.copyWith(
          dataUltimaModificacao: dataModificacao,
          dataUltimoAcesso: dataAcesso,
        );

        // Act
        final map = model.toMap();

        // Assert
        expect(map['data_ultima_modificacao'], isNotNull);
        expect(map['data_ultimo_acesso'], isNotNull);
      });
    });

    group('toEntity', () {
      test('Deve converter SenhaMestraModel para SenhaMestra', () {
        // Act
        final entity = senhaMestraModel.toEntity();

        // Assert
        expect(entity, isA<SenhaMestra>());
        expect(entity.hashSenha, equals(senhaMestraModel.hashSenha));
        expect(entity.dataCriacao, equals(senhaMestraModel.dataCriacao));
      });
    });

    group('toUpdateMap', () {
      test('Deve retornar Map sem data_criacao', () {
        // Act
        final updateMap = senhaMestraModel.toUpdateMap();

        // Assert
        expect(updateMap.containsKey('data_criacao'), isFalse);
        expect(updateMap.containsKey('hash_senha'), isTrue);
        expect(updateMap.containsKey('tentativas_falhas'), isTrue);
      });
    });

    group('Métodos de registro', () {
      test('Deve registrar acesso com sucesso', () {
        // Arrange
        final model = senhaMestraModel
            .registrarTentativaFalha()
            .registrarTentativaFalha();
        expect(model.tentativasFalhas, equals(2));

        // Act
        final modelComAcesso = model.registrarAcessoSucesso();

        // Assert
        expect(modelComAcesso.tentativasFalhas, equals(0));
        expect(modelComAcesso.dataUltimoAcesso, isNotNull);
      });

      test('Deve registrar tentativa falha', () {
        // Act
        final modelComFalha = senhaMestraModel.registrarTentativaFalha();

        // Assert
        expect(modelComFalha.tentativasFalhas, equals(1));
      });

      test('Deve resetar tentativas falhas', () {
        // Arrange
        var model = senhaMestraModel;
        for (int i = 0; i < 3; i++) {
          model = model.registrarTentativaFalha();
        }
        expect(model.tentativasFalhas, equals(3));

        // Act
        final modelResetado = model.resetarTentativasFalhas();

        // Assert
        expect(modelResetado.tentativasFalhas, equals(0));
      });

      test('Deve atualizar hash', () {
        // Arrange
        const novoHash = 'z9y8x7w6v5u4t3s2r1q0p9o8n7m6l5k4j3i2h1g0f9e8d7c6b5a4';

        // Act
        final modelAtualizado = senhaMestraModel.atualizarHash(novoHash);

        // Assert
        expect(modelAtualizado.hashSenha, equals(novoHash));
        expect(modelAtualizado.dataUltimaModificacao, isNotNull);
        expect(modelAtualizado.tentativasFalhas, equals(0));
      });
    });

    group('validar', () {
      test('Deve retornar Map vazio para senha mestra válida', () {
        // Act
        final erros = senhaMestraModel.validar();

        // Assert
        expect(erros, isEmpty);
      });

      test('Deve retornar erro se hash estiver vazio', () {
        // Arrange
        final modelInvalido = senhaMestraModel.copyWith(hashSenha: '');

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('hash_senha'), isTrue);
        expect(erros['hash_senha'], contains('não pode ser vazio'));
      });

      test('Deve retornar erro se hash for muito curto', () {
        // Arrange
        final modelInvalido = senhaMestraModel.copyWith(hashSenha: 'curto');

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('hash_senha'), isTrue);
        expect(erros['hash_senha'], contains('muito curto'));
      });

      test('Deve retornar erro se tentativas falhas for negativo', () {
        // Arrange
        final modelInvalido = senhaMestraModel.copyWith(tentativasFalhas: -1);

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('tentativas_falhas'), isTrue);
        expect(erros['tentativas_falhas'], contains('não pode ser negativo'));
      });

      test('Deve retornar erro se tentativas falhas for muito alto', () {
        // Arrange
        final modelInvalido = senhaMestraModel.copyWith(tentativasFalhas: 101);

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('tentativas_falhas'), isTrue);
        expect(erros['tentativas_falhas'], contains('muito alto'));
      });

      test(
        'Deve retornar erro se data de modificação for anterior à criação',
        () {
          // Arrange
          final dataAnterior = dataTest.subtract(const Duration(days: 1));
          final modelInvalido = senhaMestraModel.copyWith(
            dataUltimaModificacao: dataAnterior,
          );

          // Act
          final erros = modelInvalido.validar();

          // Assert
          expect(erros.containsKey('data_ultima_modificacao'), isTrue);
          expect(
            erros['data_ultima_modificacao'],
            contains('anterior à criação'),
          );
        },
      );

      test('Deve retornar erro se data de acesso for anterior à criação', () {
        // Arrange
        final dataAnterior = dataTest.subtract(const Duration(days: 1));
        final modelInvalido = senhaMestraModel.copyWith(
          dataUltimoAcesso: dataAnterior,
        );

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('data_ultimo_acesso'), isTrue);
        expect(erros['data_ultimo_acesso'], contains('anterior à criação'));
      });
    });

    group('toJson', () {
      test('Deve retornar JSON com hash parcialmente oculto', () {
        // Act
        final json = senhaMestraModel.toJson();

        // Assert
        expect(json, contains('a1b2...'));
        expect(json, isNot(contains(hashTest)));
      });

      test('Deve proteger hash curto', () {
        // Arrange
        final modelHashCurto = senhaMestraModel.copyWith(hashSenha: 'abc123');

        // Act
        final json = modelHashCurto.toJson();

        // Assert
        expect(json, contains('[HASH_PROTEGIDO]'));
      });
    });

    group('obterEstatisticas', () {
      test('Deve retornar Map com todas as estatísticas', () {
        // Act
        final stats = senhaMestraModel.obterEstatisticas();

        // Assert
        expect(stats, isA<Map<String, dynamic>>());
        expect(stats.containsKey('dias_desde_criacao'), isTrue);
        expect(stats.containsKey('nivel_seguranca'), isTrue);
        expect(stats.containsKey('deve_trocar'), isTrue);
        expect(stats.containsKey('esta_bloqueada'), isTrue);
        expect(stats.containsKey('tentativas_restantes'), isTrue);
        expect(stats.containsKey('tentativas_falhas'), isTrue);
        expect(stats.containsKey('foi_modificada'), isTrue);
        expect(stats.containsKey('ja_foi_acessada'), isTrue);
      });

      test('Deve retornar valores corretos nas estatísticas', () {
        // Arrange
        final model = senhaMestraModel
            .registrarTentativaFalha()
            .registrarTentativaFalha();

        // Act
        final stats = model.obterEstatisticas();

        // Assert
        expect(stats['tentativas_falhas'], equals(2));
        expect(stats['tentativas_restantes'], equals(3));
        expect(stats['esta_bloqueada'], isFalse);
        expect(stats['foi_modificada'], isFalse);
        expect(stats['ja_foi_acessada'], isFalse);
      });
    });

    group('Backup e Restauração', () {
      test('Deve criar backup de metadados sem hash', () {
        // Act
        final backup = senhaMestraModel.criarBackupMetadados();

        // Assert
        expect(backup, isA<Map<String, dynamic>>());
        expect(backup.containsKey('hash_senha'), isFalse);
        expect(backup.containsKey('data_criacao'), isTrue);
        expect(backup.containsKey('versao_backup'), isTrue);
        expect(backup.containsKey('data_backup'), isTrue);
      });

      test('Deve restaurar de backup mantendo hash atual', () {
        // Arrange
        final backup = {
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_ultima_modificacao': '2024-01-15T14:30:00.000',
          'data_ultimo_acesso': '2024-01-20T09:15:00.000',
        };
        const novoHash = 'novo_hash_123456789012345678901234567890ab';

        // Act
        final modelRestaurado = SenhaMestraModel.restaurarDeBackup(
          hashAtual: novoHash,
          backup: backup,
        );

        // Assert
        expect(modelRestaurado.hashSenha, equals(novoHash));
        expect(modelRestaurado.tentativasFalhas, equals(0));
        expect(modelRestaurado.dataUltimaModificacao, isNotNull);
      });
    });

    group('toMapPublico', () {
      test('Deve retornar Map sem hash', () {
        // Act
        final mapPublico = senhaMestraModel.toMapPublico();

        // Assert
        expect(mapPublico.containsKey('hash_senha'), isFalse);
        expect(mapPublico.containsKey('data_criacao'), isTrue);
        expect(mapPublico.containsKey('nivel_seguranca'), isTrue);
        expect(mapPublico.containsKey('tentativas_restantes'), isTrue);
      });
    });

    group('SenhaMestraModel.vazio', () {
      test('Deve criar model vazio', () {
        // Act
        final modelVazio = SenhaMestraModel.vazio();

        // Assert
        expect(modelVazio.hashSenha, isEmpty);
        expect(modelVazio.tentativasFalhas, equals(0));
        expect(modelVazio.dataUltimaModificacao, isNull);
      });
    });

    group('Extensão de Segurança', () {
      test('Deve validar hash com formato SHA-256', () {
        // Arrange
        const hashSha256 =
            'a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2';
        final model = senhaMestraModel.copyWith(hashSenha: hashSha256);

        // Act & Assert
        expect(model.hashParecerValido, isTrue);
      });

      test('Deve invalidar hash muito curto', () {
        // Arrange
        final modelInvalido = senhaMestraModel.copyWith(hashSenha: 'curto');

        // Act & Assert
        expect(modelInvalido.hashParecerValido, isFalse);
      });

      test('Deve calcular pontuação de segurança', () {
        // Act
        final pontuacao = senhaMestraModel.pontuacaoSeguranca;

        // Assert
        expect(pontuacao, isA<int>());
        expect(pontuacao, greaterThanOrEqualTo(0));
        expect(pontuacao, lessThanOrEqualTo(100));
      });

      test('Deve detectar necessidade de atenção com muitas tentativas', () {
        // Arrange
        var model = senhaMestraModel;
        for (int i = 0; i < 3; i++) {
          model = model.registrarTentativaFalha();
        }

        // Act & Assert
        expect(model.precisaAtencao, isTrue);
      });

      test('Deve retornar mensagem de status apropriada', () {
        // Act
        final mensagem = senhaMestraModel.mensagemStatus;

        // Assert
        expect(mensagem, isA<String>());
        expect(mensagem, isNotEmpty);
      });

      test('Deve retornar mensagem de bloqueio quando bloqueada', () {
        // Arrange
        var model = senhaMestraModel;
        for (int i = 0; i < 5; i++) {
          model = model.registrarTentativaFalha();
        }

        // Act
        final mensagem = model.mensagemStatus;

        // Assert
        expect(mensagem, contains('bloqueada'));
      });
    });

    group('toString e toStringSafe', () {
      test('Deve proteger hash em toString', () {
        // Act
        final str = senhaMestraModel.toString();

        // Assert
        expect(str, contains('[PROTEGIDO]'));
        expect(str, isNot(contains(hashTest)));
      });

      test('Deve mostrar hash parcial em toStringSafe', () {
        // Act
        final str = senhaMestraModel.toStringSafe();

        // Assert
        expect(str, contains('a1b2...'));
        expect(str, contains('tentativas:'));
        expect(str, contains('seguranca:'));
      });
    });

    group('Extensão SenhaMestraToModelExtension', () {
      test('Deve converter SenhaMestra para SenhaMestraModel', () {
        // Arrange
        final senhaMestra = SenhaMestra.nova(hashSenha: hashTest);

        // Act
        final model = senhaMestra.toModel();

        // Assert
        expect(model, isA<SenhaMestraModel>());
        expect(model.hashSenha, equals(senhaMestra.hashSenha));
      });
    });
  });
}
