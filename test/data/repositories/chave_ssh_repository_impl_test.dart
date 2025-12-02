import 'package:cofre_de_senhas/core/constants/database_constants.dart';
import 'package:cofre_de_senhas/data/models/chave_ssh_model.dart';
import 'package:cofre_de_senhas/data/repositories/chave_ssh_repository_impl.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDatabaseService extends Mock implements IDatabaseService {}

class MockCriptografiaService extends Mock implements ICriptografiaService {}

void main() {
  late ChaveSSHRepositoryImpl repository;
  late MockDatabaseService mockDatabaseService;
  late MockCriptografiaService mockCriptografiaService;

  setUp(() {
    mockDatabaseService = MockDatabaseService();
    mockCriptografiaService = MockCriptografiaService();
    repository = ChaveSSHRepositoryImpl(
      databaseService: mockDatabaseService,
      criptografiaService: mockCriptografiaService,
    );
  });

  final tData = DateTime(2025, 1, 1);
  final tChaveSSH = ChaveSSH(
    id: '1',
    nome: 'Teste',
    chavePublica: 'pub',
    chavePrivada: 'priv',
    descricao: 'desc',
    dataCriacao: tData,
    dataModificacao: tData,
  );
  const tId = '1';

  final tChaveSSHModel = ChaveSSHModel.fromEntity(tChaveSSH);
  final tMap = tChaveSSHModel.toMap();
  // O repositório espera que o banco retorne a chave privada criptografada
  final tMapEncrypted = Map<String, dynamic>.from(tMap);
  tMapEncrypted['chave_privada'] = 'encrypted_priv';

  group('listarTodas', () {
    test('should return list of ChaveSSH on success', () async {
      when(() => mockDatabaseService.consultar(any()))
          .thenAnswer((_) async => [tMapEncrypted]);
      when(() => mockCriptografiaService.descriptografar('encrypted_priv'))
          .thenReturn('priv');

      final result = await repository.listarTodas();

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should be Right'),
        (r) {
          expect(r.length, 1);
          expect(r.first.chavePrivada, 'priv');
        },
      );
      verify(() => mockDatabaseService.consultar(any())).called(1);
      verify(() => mockCriptografiaService.descriptografar('encrypted_priv'))
          .called(1);
    });
  });

  group('adicionar', () {
    test('should return true on success', () async {
      when(() => mockCriptografiaService.criptografar('priv'))
          .thenReturn('encrypted_priv');
      when(() => mockDatabaseService.inserir(
            DatabaseConstants.tabelaChavesSSH,
            any(),
          )).thenAnswer((_) async => 1);

      final result = await repository.adicionar(tChaveSSH);

      expect(result, const Right(unit));
      verify(() => mockCriptografiaService.criptografar('priv')).called(1);
      verify(() => mockDatabaseService.inserir(
            DatabaseConstants.tabelaChavesSSH,
            any(),
          )).called(1);
    });
  });

  group('atualizar', () {
    test('should return true on success', () async {
      when(() => mockCriptografiaService.criptografar('priv'))
          .thenReturn('encrypted_priv');
      // Mock para existe()
      when(() => mockDatabaseService.consultar(any())).thenAnswer((_) async => [
            {'total': 1}
          ]);
      when(() => mockDatabaseService.atualizar(
            DatabaseConstants.tabelaChavesSSH,
            any(),
            any(),
          )).thenAnswer((_) async => 1);

      final result = await repository.atualizar(tChaveSSH);

      expect(result, const Right(unit));
      verify(() => mockCriptografiaService.criptografar('priv')).called(1);
      verify(() => mockDatabaseService.atualizar(
            DatabaseConstants.tabelaChavesSSH,
            any(),
            any(),
          )).called(1);
    });
  });

  group('excluir', () {
    test('should return true on success', () async {
      // Mock para existe()
      when(() => mockDatabaseService.consultar(any())).thenAnswer((_) async => [
            {'total': 1}
          ]);
      when(() => mockDatabaseService.excluir(
            DatabaseConstants.tabelaChavesSSH,
            any(),
          )).thenAnswer((_) async => 1);

      final result = await repository.excluir(tId);

      expect(result, const Right(unit));
      verify(() => mockDatabaseService.excluir(
            DatabaseConstants.tabelaChavesSSH,
            any(),
          )).called(1);
    });
  });
}
