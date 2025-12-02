// test/unit/domain/usecases/credencial/adicionar_credencial_usecase_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/adicionar_credencial_usecase.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';

class MockCredencialRepository extends Mock implements ICredencialRepository {}

void main() {
  late AdicionarCredencialUseCase usecase;
  late MockCredencialRepository mockRepository;

  setUp(() {
    mockRepository = MockCredencialRepository();
    usecase = AdicionarCredencialUseCase(mockRepository);
  });

  setUpAll(() {
    registerFallbackValue(Credencial.vazia());
  });

  group('AdicionarCredencialUseCase', () {
    final credencialValida = Credencial.nova(
      nome: 'Gmail',
      login: 'usuario@gmail.com',
      email: 'usuario@gmail.com',
      senha: 'senha123',
      notas: 'Conta principal',
    );

    test('Deve adicionar credencial válida com sucesso', () async {
      // Arrange
      when(
        () => mockRepository.adicionar(any()),
      ).thenAnswer((_) async => const Right(unit));

      // Act
      final result = await usecase(credencialValida);

      // Assert
      expect(result, equals(const Right(unit)));
      verify(() => mockRepository.adicionar(any())).called(1);
    });

    test('Deve retornar erro se credencial não tiver nome', () async {
      // Arrange
      final credencialSemNome = Credencial.nova(
        nome: '',
        login: 'usuario@gmail.com',
        email: 'usuario@gmail.com',
        senha: 'senha123',
      );

      // Act
      final result = await usecase(credencialSemNome);

      // Assert
      expect(result.isLeft(), true);
      result.fold((failure) {
        expect(failure, isA<ValidacaoFailure>());
        expect(failure.mensagem, contains('Nome'));
      }, (_) => fail('Deveria retornar erro'));
      verifyNever(() => mockRepository.adicionar(any()));
    });

    test('Deve retornar erro se credencial não tiver login', () async {
      // Arrange
      final credencialSemLogin = Credencial.nova(
        nome: 'Gmail',
        login: '',
        email: 'usuario@gmail.com',
        senha: 'senha123',
      );

      // Act
      final result = await usecase(credencialSemLogin);

      // Assert
      expect(result.isLeft(), true);
      result.fold((failure) {
        expect(failure, isA<ValidacaoFailure>());
        expect(failure.mensagem, contains('Login'));
      }, (_) => fail('Deveria retornar erro'));
    });

    test('Deve retornar erro se credencial não tiver senha', () async {
      // Arrange
      final credencialSemSenha = Credencial.nova(
        nome: 'Gmail',
        login: 'usuario@gmail.com',
        email: 'usuario@gmail.com',
        senha: '',
      );

      // Act
      final result = await usecase(credencialSemSenha);

      // Assert
      expect(result.isLeft(), true);
      result.fold((failure) {
        expect(failure, isA<ValidacaoFailure>());
        expect(failure.mensagem, contains('Senha'));
      }, (_) => fail('Deveria retornar erro'));
    });

    test('Deve retornar erro se email for inválido', () async {
      // Arrange
      final credencialEmailInvalido = Credencial.nova(
        nome: 'Gmail',
        login: 'usuario@gmail.com',
        email: 'email-invalido',
        senha: 'senha123',
      );

      // Act
      final result = await usecase(credencialEmailInvalido);

      // Assert
      expect(result.isLeft(), true);
      result.fold((failure) {
        expect(failure, isA<ValidacaoFailure>());
        expect(failure.mensagem, contains('mail'));
      }, (_) => fail('Deveria retornar erro'));
    });

    test('Deve propagar erro do repositório', () async {
      // Arrange
      when(
        () => mockRepository.adicionar(any()),
      ).thenAnswer((_) async => Left(DatabaseFailure.erroAoInserir()));

      // Act
      final result = await usecase(credencialValida);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (_) => fail('Deveria retornar erro'),
      );
    });
  });
}
