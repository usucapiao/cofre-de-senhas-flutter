import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/entities/par_chaves_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/adicionar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/atualizar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/excluir_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/gerar_par_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/buscar_chaves_ssh_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/chave_ssh/pesquisar_chave_ssh_usecase.dart';
import 'package:cofre_de_senhas/services/ssh/i_gerador_chaves_ssh_service.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockChaveSSHRepository extends Mock implements IChaveSSHRepository {}

class MockGeradorChavesSSHService extends Mock
    implements IGeradorChavesSSHService {}

/// Testes unitários para os UseCases de Chave SSH.
///
/// Verifica a interação correta entre os UseCases e o Repositório/Serviço mockados.
void main() {
  late MockChaveSSHRepository mockRepository;
  late MockGeradorChavesSSHService mockService;

  late AdicionarChaveSSHUseCase adicionarUseCase;
  late AtualizarChaveSSHUseCase atualizarUseCase;
  late ExcluirChaveSSHUseCase excluirUseCase;
  late BuscarChavesSSHUseCase listarUseCase;
  late PesquisarChaveSSHUseCase pesquisarUseCase;
  late GerarParChavesSSHUseCase gerarUseCase;

  setUp(() {
    mockRepository = MockChaveSSHRepository();
    mockService = MockGeradorChavesSSHService();

    adicionarUseCase = AdicionarChaveSSHUseCase(mockRepository);
    atualizarUseCase = AtualizarChaveSSHUseCase(mockRepository);
    excluirUseCase = ExcluirChaveSSHUseCase(mockRepository);
    listarUseCase = BuscarChavesSSHUseCase(mockRepository);
    pesquisarUseCase = PesquisarChaveSSHUseCase(mockRepository);
    gerarUseCase = GerarParChavesSSHUseCase(mockService);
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

  group('AdicionarChaveSSHUseCase', () {
    test('should call repository.adicionar', () async {
      when(() => mockRepository.adicionar(tChaveSSH))
          .thenAnswer((_) async => const Right(unit));

      final result = await adicionarUseCase(tChaveSSH);

      expect(result, const Right(unit));
      verify(() => mockRepository.adicionar(tChaveSSH)).called(1);
    });
  });

  group('AtualizarChaveSSHUseCase', () {
    test('should call repository.atualizar', () async {
      when(() => mockRepository.atualizar(tChaveSSH))
          .thenAnswer((_) async => const Right(unit));

      final result = await atualizarUseCase(tChaveSSH);

      expect(result, const Right(unit));
      verify(() => mockRepository.atualizar(tChaveSSH)).called(1);
    });
  });

  group('ExcluirChaveSSHUseCase', () {
    test('should call repository.excluir', () async {
      const tId = '1';
      when(() => mockRepository.excluir(tId))
          .thenAnswer((_) async => const Right(unit));

      final result = await excluirUseCase(tId);

      expect(result, const Right(unit));
      verify(() => mockRepository.excluir(tId)).called(1);
    });
  });

  group('BuscarChavesSSHUseCase', () {
    test('should call repository.listarTodas', () async {
      final tList = [tChaveSSH];
      when(() => mockRepository.listarTodas())
          .thenAnswer((_) async => Right(tList));

      final result = await listarUseCase();

      expect(result.isRight(), true);
      expect(result.getOrElse(() => []), tList);
      verify(() => mockRepository.listarTodas()).called(1);
    });
  });

  group('PesquisarChaveSSHUseCase', () {
    test('should call repository.pesquisar', () async {
      const tTermo = 'Teste';
      final tList = [tChaveSSH];
      when(() => mockRepository.pesquisar(tTermo))
          .thenAnswer((_) async => Right(tList));

      final result = await pesquisarUseCase(tTermo);

      expect(result.isRight(), true);
      expect(result.getOrElse(() => []), tList);
      verify(() => mockRepository.pesquisar(tTermo)).called(1);
    });
  });

  group('GerarParChavesSSHUseCase', () {
    test('should call service.gerarChaves', () async {
      const tPar = ParChavesSSH(publicKey: 'pub', privateKey: 'priv');
      when(() => mockService.gerarChaves(
            tipo: any(named: 'tipo'),
            bits: any(named: 'bits'),
            comentario: any(named: 'comentario'),
          )).thenAnswer((_) async => const Right(tPar));

      final result = await gerarUseCase();

      expect(result, const Right(tPar));
      verify(() => mockService.gerarChaves(
            tipo: 'RSA',
            bits: 2048,
            comentario: '',
          )).called(1);
    });
  });
}
