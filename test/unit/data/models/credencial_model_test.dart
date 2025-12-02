// test/unit/data/models/credencial_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:cofre_de_senhas/data/models/credencial_model.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';

void main() {
  group('CredencialModel', () {
    final dataTest = DateTime(2024, 1, 1, 10, 0, 0);
    
    final credencialModel = CredencialModel(
      id: '123',
      nome: 'Gmail',
      login: 'usuario@gmail.com',
      email: 'usuario@gmail.com',
      senha: 'senha_criptografada',
      notas: 'Minha conta principal',
      dataCriacao: dataTest,
      dataModificacao: dataTest,
    );

    group('fromEntity', () {
      test('Deve criar CredencialModel a partir de Credencial', () {
        // Arrange
        final credencial = Credencial(
          id: '123',
          nome: 'Gmail',
          login: 'usuario@gmail.com',
          email: 'usuario@gmail.com',
          senha: 'senha123',
          notas: 'Notas',
          dataCriacao: dataTest,
          dataModificacao: dataTest,
        );

        // Act
        final model = CredencialModel.fromEntity(credencial);

        // Assert
        expect(model.id, equals(credencial.id));
        expect(model.nome, equals(credencial.nome));
        expect(model.login, equals(credencial.login));
        expect(model.email, equals(credencial.email));
        expect(model.senha, equals(credencial.senha));
        expect(model.notas, equals(credencial.notas));
      });
    });

    group('fromMap', () {
      test('Deve criar CredencialModel a partir de Map válido', () {
        // Arrange
        final map = {
          'id': '123',
          'nome': 'Gmail',
          'login': 'usuario@gmail.com',
          'email': 'usuario@gmail.com',
          'senha': 'senha_criptografada',
          'notas': 'Minha conta',
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_modificacao': '2024-01-01T10:00:00.000',
        };

        // Act
        final model = CredencialModel.fromMap(map);

        // Assert
        expect(model.id, equals('123'));
        expect(model.nome, equals('Gmail'));
        expect(model.login, equals('usuario@gmail.com'));
        expect(model.email, equals('usuario@gmail.com'));
        expect(model.senha, equals('senha_criptografada'));
        expect(model.notas, equals('Minha conta'));
      });

      test('Deve tratar valores nulos com segurança', () {
        // Arrange
        final map = {
          'id': '123',
          'nome': 'Gmail',
          'login': 'usuario@gmail.com',
          'email': null,
          'senha': 'senha123',
          'notas': null,
          'data_criacao': '2024-01-01T10:00:00.000',
          'data_modificacao': '2024-01-01T10:00:00.000',
        };

        // Act
        final model = CredencialModel.fromMap(map);

        // Assert
        expect(model.email, equals(''));
        expect(model.notas, equals(''));
      });

      test('Deve tratar data inválida retornando DateTime.now()', () {
        // Arrange
        final map = {
          'id': '123',
          'nome': 'Gmail',
          'login': 'usuario@gmail.com',
          'email': 'usuario@gmail.com',
          'senha': 'senha123',
          'notas': '',
          'data_criacao': 'data_invalida',
          'data_modificacao': 'data_invalida',
        };

        // Act
        final model = CredencialModel.fromMap(map);

        // Assert
        expect(model.dataCriacao, isA<DateTime>());
        expect(model.dataModificacao, isA<DateTime>());
      });
    });

    group('toMap', () {
      test('Deve converter CredencialModel para Map', () {
        // Act
        final map = credencialModel.toMap();

        // Assert
        expect(map['id'], equals('123'));
        expect(map['nome'], equals('Gmail'));
        expect(map['login'], equals('usuario@gmail.com'));
        expect(map['email'], equals('usuario@gmail.com'));
        expect(map['senha'], equals('senha_criptografada'));
        expect(map['notas'], equals('Minha conta principal'));
        expect(map['data_criacao'], isA<String>());
        expect(map['data_modificacao'], isA<String>());
      });
    });

    group('toEntity', () {
      test('Deve converter CredencialModel para Credencial', () {
        // Act
        final entity = credencialModel.toEntity();

        // Assert
        expect(entity, isA<Credencial>());
        expect(entity.id, equals(credencialModel.id));
        expect(entity.nome, equals(credencialModel.nome));
        expect(entity.login, equals(credencialModel.login));
      });
    });

    group('toUpdateMap', () {
      test('Deve retornar Map sem id e data_criacao', () {
        // Act
        final updateMap = credencialModel.toUpdateMap();

        // Assert
        expect(updateMap.containsKey('id'), isFalse);
        expect(updateMap.containsKey('data_criacao'), isFalse);
        expect(updateMap.containsKey('nome'), isTrue);
        expect(updateMap.containsKey('login'), isTrue);
        expect(updateMap.containsKey('senha'), isTrue);
      });
    });

    group('validar', () {
      test('Deve retornar Map vazio para credencial válida', () {
        // Act
        final erros = credencialModel.validar();

        // Assert
        expect(erros, isEmpty);
      });

      test('Deve retornar erro se nome estiver vazio', () {
        // Arrange
        final modelInvalido = credencialModel.copyWith(nome: '');

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('nome'), isTrue);
        expect(erros['nome'], contains('obrigatório'));
      });

      test('Deve retornar erro se login estiver vazio', () {
        // Arrange
        final modelInvalido = credencialModel.copyWith(login: '');

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('login'), isTrue);
      });

      test('Deve retornar erro se senha estiver vazia', () {
        // Arrange
        final modelInvalido = credencialModel.copyWith(senha: '');

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('senha'), isTrue);
      });

      test('Deve retornar erro se email for inválido', () {
        // Arrange
        final modelInvalido = credencialModel.copyWith(email: 'email-invalido');

        // Act
        final erros = modelInvalido.validar();

        // Assert
        expect(erros.containsKey('email'), isTrue);
        expect(erros['email'], contains('inválido'));
      });
    });

    group('Extensions', () {
      test('Deve converter Credencial para CredencialModel', () {
        // Arrange
        final credencial = Credencial.nova(
          nome: 'Gmail',
          login: 'user@gmail.com',
          email: 'user@gmail.com',
          senha: 'senha123',
        );

        // Act
        final model = credencial.toModel();

        // Assert
        expect(model, isA<CredencialModel>());
        expect(model.nome, equals(credencial.nome));
      });

      test('Deve filtrar lista de models', () {
        // Arrange
        final lista = [
          CredencialModel.fromEntity(Credencial.nova(
            nome: 'Gmail',
            login: 'user@gmail.com',
            email: 'user@gmail.com',
            senha: 'senha123',
          )),
          CredencialModel.fromEntity(Credencial.nova(
            nome: 'Banco',
            login: '12345',
            email: 'banco@bb.com',
            senha: 'senha456',
          )),
        ];

        // Act
        final filtrados = lista.filtrar('gmail');

        // Assert
        expect(filtrados.length, equals(1));
        expect(filtrados.first.nome, equals('Gmail'));
      });

      test('Deve ordenar lista por nome', () {
        // Arrange
        final lista = [
          CredencialModel.fromEntity(Credencial.nova(
            nome: 'Zebra',
            login: 'user1',
            email: 'user1@test.com',
            senha: 'senha1',
          )),
          CredencialModel.fromEntity(Credencial.nova(
            nome: 'Apple',
            login: 'user2',
            email: 'user2@test.com',
            senha: 'senha2',
          )),
        ];

        // Act
        final ordenados = lista.ordenarPorNome();

        // Assert
        expect(ordenados.first.nome, equals('Apple'));
        expect(ordenados.last.nome, equals('Zebra'));
      });
    });

    group('Serialização completa', () {
      test('Deve manter dados após toMap e fromMap', () {
        // Act
        final map = credencialModel.toMap();
        final modelReconstruido = CredencialModel.fromMap(map);

        // Assert
        expect(modelReconstruido.id, equals(credencialModel.id));
        expect(modelReconstruido.nome, equals(credencialModel.nome));
        expect(modelReconstruido.login, equals(credencialModel.login));
        expect(modelReconstruido.email, equals(credencialModel.email));
        expect(modelReconstruido.senha, equals(credencialModel.senha));
        expect(modelReconstruido.notas, equals(credencialModel.notas));
      });
    });
  });
}