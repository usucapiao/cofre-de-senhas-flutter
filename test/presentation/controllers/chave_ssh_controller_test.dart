import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/entities/par_chaves_ssh.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/adicionar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/atualizar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chave_ssh_por_id_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/excluir_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/gerar_par_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/pesquisar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/presentation/controllers/chave_ssh_controller.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdicionarChaveSSHUseCase extends Mock
    implements AdicionarChaveSSHUseCase {}

class MockAtualizarChaveSSHUseCase extends Mock
    implements AtualizarChaveSSHUseCase {}

class MockExcluirChaveSSHUseCase extends Mock
    implements ExcluirChaveSSHUseCase {}

class MockBuscarChavesSSHUseCase extends Mock
    implements BuscarChavesSSHUseCase {}

class MockBuscarChaveSSHPorIdUseCase extends Mock
    implements BuscarChaveSSHPorIdUseCase {}

class MockPesquisarChaveSSHUseCase extends Mock
    implements PesquisarChaveSSHUseCase {}

class MockGerarParChavesSSHUseCase extends Mock
    implements GerarParChavesSSHUseCase {}

void main() {
  late ChaveSSHController controller;
  late MockAdicionarChaveSSHUseCase mockAdicionar;
  late MockAtualizarChaveSSHUseCase mockAtualizar;
  late MockExcluirChaveSSHUseCase mockExcluir;
  late MockBuscarChavesSSHUseCase mockBuscar;
  late MockBuscarChaveSSHPorIdUseCase mockBuscarPorId;
  late MockPesquisarChaveSSHUseCase mockPesquisar;
  late MockGerarParChavesSSHUseCase mockGerar;

  setUp(() {
    mockAdicionar = MockAdicionarChaveSSHUseCase();
    mockAtualizar = MockAtualizarChaveSSHUseCase();
    mockExcluir = MockExcluirChaveSSHUseCase();
    mockBuscar = MockBuscarChavesSSHUseCase();
    mockBuscarPorId = MockBuscarChaveSSHPorIdUseCase();
    mockPesquisar = MockPesquisarChaveSSHUseCase();
    mockGerar = MockGerarParChavesSSHUseCase();

    controller = ChaveSSHController(
      adicionarUseCase: mockAdicionar,
      atualizarUseCase: mockAtualizar,
      excluirUseCase: mockExcluir,
      buscarUseCase: mockBuscar,
      buscarPorIdUseCase: mockBuscarPorId,
      pesquisarUseCase: mockPesquisar,
      gerarChavesUseCase: mockGerar,
    );
  });

  final tChaveSSH = ChaveSSH(
    id: '1',
    nome: 'Teste',
    chavePublica: 'pub',
    chavePrivada: 'priv',
    descricao: 'desc',
    dataCriacao: DateTime(2025),
    dataModificacao: DateTime(2025),
  );

  group('carregarChaves', () {
    test('should update chaves list on success', () async {
      when(() => mockBuscar()).thenAnswer((_) async => Right([tChaveSSH]));

      await controller.carregarChaves();

      expect(controller.chaves, [tChaveSSH]);
      expect(controller.carregando, false);
      expect(controller.temErro, false);
    });

    test('should set error on failure', () async {
      when(() => mockBuscar()).thenAnswer(
          (_) async => const Left(DatabaseFailure(mensagem: 'Erro')));

      await controller.carregarChaves();

      expect(controller.chaves, isEmpty);
      expect(controller.carregando, false);
      expect(controller.temErro, true);
      expect(controller.mensagemErro, 'Erro');
    });
  });

  group('adicionarChave', () {
    test('should return true and reload keys on success', () async {
      when(() => mockAdicionar(tChaveSSH))
          .thenAnswer((_) async => const Right(unit));
      when(() => mockBuscar()).thenAnswer((_) async => Right([tChaveSSH]));

      final result = await controller.adicionarChave(tChaveSSH);

      expect(result, true);
      verify(() => mockAdicionar(tChaveSSH)).called(1);
      verify(() => mockBuscar()).called(1);
    });
  });

  group('gerarParChaves', () {
    test('should return ParChavesSSH on success', () async {
      const tPar = ParChavesSSH(publicKey: 'pub', privateKey: 'priv');
      when(() => mockGerar(
            tipo: any(named: 'tipo'),
            bits: any(named: 'bits'),
            comentario: any(named: 'comentario'),
          )).thenAnswer((_) async => const Right(tPar));

      final result = await controller.gerarParChaves();

      expect(result, tPar);
      expect(controller.temErro, false);
    });

    test('should return null and set error on failure', () async {
      when(() => mockGerar(
                tipo: any(named: 'tipo'),
                bits: any(named: 'bits'),
                comentario: any(named: 'comentario'),
              ))
          .thenAnswer(
              (_) async => const Left(DatabaseFailure(mensagem: 'Erro')));

      final result = await controller.gerarParChaves();

      expect(result, null);
      expect(controller.temErro, true);
      expect(controller.mensagemErro, 'Erro');
    });
  });
}
