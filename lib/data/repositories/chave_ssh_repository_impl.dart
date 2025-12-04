import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/data/models/chave_ssh_model.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/constants/database_constants.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Implementação do repositório de Chaves SSH.
///
/// Responsável por persistir e recuperar chaves SSH utilizando o [IDatabaseService].
/// Garante que a chave privada seja criptografada antes de salvar e descriptografada ao ler.
class ChaveSSHRepositoryImpl implements IChaveSSHRepository {
  final IDatabaseService databaseService;
  final ICriptografiaService criptografiaService;

  ChaveSSHRepositoryImpl({
    required this.databaseService,
    required this.criptografiaService,
  });

  /// Lista todas as chaves SSH cadastradas.
  ///
  /// Recupera todos os registros da tabela, converte para [ChaveSSHModel],
  /// descriptografa a chave privada e retorna uma lista de entidades [ChaveSSH].
  @override
  Future<Either<Failure, List<ChaveSSH>>> listarTodas() async {
    try {
      // Consulta SQL para buscar todas as chaves ordenadas por nome
      final query = '''
        SELECT * FROM ${DatabaseConstants.tabelaChavesSSH}
        ORDER BY ${DatabaseConstants.colChaveSSHNome} ASC
      ''';

      final result = await databaseService.consultar(query);

      final chaves = result.map((map) {
        final model = ChaveSSHModel.fromMap(map);
        // Descriptografa a chave privada para uso na aplicação
        final chavePrivadaDescriptografada =
            criptografiaService.descriptografar(
          model.chavePrivada,
        );
        return model
            .copyWith(chavePrivada: chavePrivadaDescriptografada)
            .toEntity();
      }).toList();

      return Right(chaves);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao listar chaves SSH: $e',
          codigo: 'DB_LIST_SSH_ERROR',
        ),
      );
    }
  }

  /// Busca uma chave SSH pelo seu ID.
  ///
  /// Retorna [NaoEncontradoFailure] se o ID não existir.
  @override
  Future<Either<Failure, ChaveSSH>> buscarPorId(String id) async {
    try {
      // Consulta SQL para buscar uma chave específica pelo ID
      final query = '''
        SELECT * FROM ${DatabaseConstants.tabelaChavesSSH}
        WHERE ${DatabaseConstants.colChaveSSHId} = '$id'
      ''';

      final result = await databaseService.consultar(query);

      if (result.isEmpty) {
        return const Left(NaoEncontradoFailure(
          mensagem: 'Chave SSH não encontrada',
          codigo: 'NOT_FOUND_SSH_KEY',
        ));
      }

      final model = ChaveSSHModel.fromMap(result.first);
      // Descriptografa a chave privada antes de retornar
      final chavePrivadaDescriptografada = criptografiaService.descriptografar(
        model.chavePrivada,
      );

      return Right(model
          .copyWith(chavePrivada: chavePrivadaDescriptografada)
          .toEntity());
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao buscar chave SSH: $e',
          codigo: 'DB_GET_SSH_ERROR',
        ),
      );
    }
  }

  /// Pesquisa chaves SSH por nome ou descrição.
  ///
  /// Utiliza `LIKE` para buscar correspondências parciais (case-insensitive).
  @override
  Future<Either<Failure, List<ChaveSSH>>> pesquisar(String termo) async {
    try {
      if (termo.isEmpty) {
        return await listarTodas();
      }

      final termoLower = termo.toLowerCase();
      // Consulta SQL com filtro LIKE para nome ou descrição
      final query = '''
        SELECT * FROM ${DatabaseConstants.tabelaChavesSSH}
        WHERE LOWER(${DatabaseConstants.colChaveSSHNome}) LIKE '%$termoLower%'
           OR LOWER(${DatabaseConstants.colChaveSSHDescricao}) LIKE '%$termoLower%'
        ORDER BY ${DatabaseConstants.colChaveSSHNome} ASC
      ''';

      final result = await databaseService.consultar(query);

      final chaves = result.map((map) {
        final model = ChaveSSHModel.fromMap(map);
        // Descriptografa a chave privada
        final chavePrivadaDescriptografada =
            criptografiaService.descriptografar(
          model.chavePrivada,
        );
        return model
            .copyWith(chavePrivada: chavePrivadaDescriptografada)
            .toEntity();
      }).toList();

      return Right(chaves);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao pesquisar chaves SSH: $e',
          codigo: 'DB_SEARCH_SSH_ERROR',
        ),
      );
    }
  }

  /// Adiciona uma nova chave SSH ao banco de dados.
  ///
  /// A chave privada é criptografada antes da persistência.
  @override
  Future<Either<Failure, Unit>> adicionar(ChaveSSH chave) async {
    try {
      final model = ChaveSSHModel.fromEntity(chave);

      // Criptografa a chave privada para segurança no banco
      final chavePrivadaCriptografada =
          criptografiaService.criptografar(model.chavePrivada);
      final modelCriptografado =
          model.copyWith(chavePrivada: chavePrivadaCriptografada);

      await databaseService.inserir(
        DatabaseConstants.tabelaChavesSSH,
        modelCriptografado.toMap(),
      );

      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao adicionar chave SSH: $e',
          codigo: 'DB_ADD_SSH_ERROR',
        ),
      );
    }
  }

  /// Atualiza os dados de uma chave SSH existente.
  ///
  /// Verifica se a chave existe antes de tentar atualizar.
  /// A chave privada é re-criptografada antes de salvar.
  @override
  Future<Either<Failure, Unit>> atualizar(ChaveSSH chave) async {
    try {
      final existeResult = await existe(chave.id);
      final chaveExiste = existeResult.fold((_) => false, (e) => e);

      if (!chaveExiste) {
        return const Left(NaoEncontradoFailure(
          mensagem: 'Chave SSH não encontrada para atualização',
          codigo: 'NOT_FOUND_SSH_KEY',
        ));
      }

      final model = ChaveSSHModel.fromEntity(chave);

      // Criptografa a chave privada atualizada
      final chavePrivadaCriptografada =
          criptografiaService.criptografar(model.chavePrivada);
      final modelCriptografado =
          model.copyWith(chavePrivada: chavePrivadaCriptografada);

      await databaseService.atualizar(
        DatabaseConstants.tabelaChavesSSH,
        modelCriptografado.toMap(),
        "${DatabaseConstants.colChaveSSHId} = '${chave.id}'",
      );

      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao atualizar chave SSH: $e',
          codigo: 'DB_UPDATE_SSH_ERROR',
        ),
      );
    }
  }

  /// Exclui uma chave SSH pelo ID.
  ///
  /// Verifica se a chave existe antes de tentar excluir.
  @override
  Future<Either<Failure, Unit>> excluir(String id) async {
    try {
      final existeResult = await existe(id);
      final chaveExiste = existeResult.fold((_) => false, (e) => e);

      if (!chaveExiste) {
        return const Left(NaoEncontradoFailure(
          mensagem: 'Chave SSH não encontrada para exclusão',
          codigo: 'NOT_FOUND_SSH_KEY',
        ));
      }

      await databaseService.excluir(
        DatabaseConstants.tabelaChavesSSH,
        "${DatabaseConstants.colChaveSSHId} = '$id'",
      );

      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao excluir chave SSH: $e',
          codigo: 'DB_DELETE_SSH_ERROR',
        ),
      );
    }
  }

  /// Verifica se uma chave SSH existe pelo ID.
  ///
  /// Retorna `true` se encontrar um registro com o ID fornecido.
  @override
  Future<Either<Failure, bool>> existe(String id) async {
    try {
      // Consulta SQL para contar registros com o ID
      final query = '''
        SELECT COUNT(*) FROM ${DatabaseConstants.tabelaChavesSSH}
        WHERE ${DatabaseConstants.colChaveSSHId} = '$id'
      ''';

      final result = await databaseService.consultar(query);

      if (result.isNotEmpty && result.first['total'] > 0) {
        return const Right(true);
      }
      return const Right(false);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao verificar existência da chave SSH: $e',
          codigo: 'DB_EXIST_SSH_ERROR',
        ),
      );
    }
  }
}
