import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/data/models/chave_ssh_model.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/constants/database_constants.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class ChaveSSHRepositoryImpl implements IChaveSSHRepository {
  final IDatabaseService databaseService;
  final ICriptografiaService criptografiaService;

  ChaveSSHRepositoryImpl({
    required this.databaseService,
    required this.criptografiaService,
  });

  @override
  Future<Either<Failure, List<ChaveSSH>>> listarTodas() async {
    try {
      final query = '''
        SELECT * FROM ${DatabaseConstants.tabelaChavesSSH}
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
          mensagem: 'Erro ao listar chaves SSH: $e',
          codigo: 'DB_LIST_SSH_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, ChaveSSH>> buscarPorId(String id) async {
    try {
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

  @override
  Future<Either<Failure, List<ChaveSSH>>> pesquisar(String termo) async {
    try {
      if (termo.isEmpty) {
        return await listarTodas();
      }

      final termoLower = termo.toLowerCase();
      final query = '''
        SELECT * FROM ${DatabaseConstants.tabelaChavesSSH}
        WHERE LOWER(${DatabaseConstants.colChaveSSHNome}) LIKE '%$termoLower%'
           OR LOWER(${DatabaseConstants.colChaveSSHDescricao}) LIKE '%$termoLower%'
        ORDER BY ${DatabaseConstants.colChaveSSHNome} ASC
      ''';

      final result = await databaseService.consultar(query);

      final chaves = result.map((map) {
        final model = ChaveSSHModel.fromMap(map);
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

  @override
  Future<Either<Failure, Unit>> adicionar(ChaveSSH chave) async {
    try {
      final model = ChaveSSHModel.fromEntity(chave);

      // Criptografa a chave privada antes de salvar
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

      // Criptografa a chave privada antes de salvar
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

  @override
  Future<Either<Failure, bool>> existe(String id) async {
    try {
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
