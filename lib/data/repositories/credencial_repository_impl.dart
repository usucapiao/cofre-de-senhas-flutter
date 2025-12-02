import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/data/models/credencial_model.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/constants/database_constants.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Implementação do repositório de credenciais
class CredencialRepositoryImpl implements ICredencialRepository {
  final IDatabaseService databaseService;
  final ICriptografiaService criptografiaService;

  CredencialRepositoryImpl({
    required this.databaseService,
    required this.criptografiaService,
  });

  @override
  Future<Either<Failure, List<Credencial>>> listarTodas() async {
    try {
      final query =
          '''
        SELECT * FROM ${DatabaseConstants.tabelaCredenciais}
        ORDER BY ${DatabaseConstants.colCredencialNome} ASC
      ''';

      final result = await databaseService.consultar(query);

      final credenciais = result.map((map) {
        final model = CredencialModel.fromMap(map);
        // Descriptografa a senha antes de retornar
        final senhaDescriptografada = criptografiaService.descriptografar(
          model.senha,
        );
        return model.copyWith(senha: senhaDescriptografada).toEntity();
      }).toList();

      return Right(credenciais);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao listar credenciais: $e',
          codigo: 'DB_LIST_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Credencial>> buscarPorId(String id) async {
    try {
      final query =
          '''
        SELECT * FROM ${DatabaseConstants.tabelaCredenciais}
        WHERE ${DatabaseConstants.colCredencialId} = '$id'
      ''';

      final result = await databaseService.consultar(query);

      if (result.isEmpty) {
        return Left(NaoEncontradoFailure.credencialNaoEncontrada());
      }

      final model = CredencialModel.fromMap(result.first);
      final senhaDescriptografada = criptografiaService.descriptografar(
        model.senha,
      );

      return Right(model.copyWith(senha: senhaDescriptografada).toEntity());
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao buscar credencial: $e',
          codigo: 'DB_GET_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<Credencial>>> pesquisar(String termo) async {
    try {
      if (termo.isEmpty) {
        return await listarTodas();
      }

      final termoLower = termo.toLowerCase();
      final query =
          '''
        SELECT * FROM ${DatabaseConstants.tabelaCredenciais}
        WHERE LOWER(${DatabaseConstants.colCredencialNome}) LIKE '%$termoLower%'
           OR LOWER(${DatabaseConstants.colCredencialLogin}) LIKE '%$termoLower%'
           OR LOWER(${DatabaseConstants.colCredencialEmail}) LIKE '%$termoLower%'
        ORDER BY ${DatabaseConstants.colCredencialNome} ASC
      ''';

      final result = await databaseService.consultar(query);

      final credenciais = result.map((map) {
        final model = CredencialModel.fromMap(map);
        final senhaDescriptografada = criptografiaService.descriptografar(
          model.senha,
        );
        return model.copyWith(senha: senhaDescriptografada).toEntity();
      }).toList();

      return Right(credenciais);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao pesquisar credenciais: $e',
          codigo: 'DB_SEARCH_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> adicionar(Credencial credencial) async {
    try {
      final model = CredencialModel.fromEntity(credencial);

      // Criptografa a senha antes de salvar
      final senhaCriptografada = criptografiaService.criptografar(model.senha);
      final modelCriptografado = model.copyWith(senha: senhaCriptografada);

      await databaseService.inserir(
        DatabaseConstants.tabelaCredenciais,
        modelCriptografado.toMap(),
      );

      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao adicionar credencial: $e',
          codigo: 'DB_INSERT_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> atualizar(Credencial credencial) async {
    try {
      // Verifica se existe
      final existeResult = await existe(credencial.id);
      final credencialExiste = existeResult.fold((_) => false, (e) => e);

      if (!credencialExiste) {
        return Left(NaoEncontradoFailure.credencialNaoEncontrada());
      }

      final model = CredencialModel.fromEntity(credencial);

      // Criptografa a senha antes de salvar
      final senhaCriptografada = criptografiaService.criptografar(model.senha);
      final modelCriptografado = model.copyWith(senha: senhaCriptografada);

      await databaseService.atualizar(
        DatabaseConstants.tabelaCredenciais,
        modelCriptografado.toMap(),
        "${DatabaseConstants.colCredencialId} = '${credencial.id}'",
      );

      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao atualizar credencial: $e',
          codigo: 'DB_UPDATE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> excluir(String id) async {
    try {
      // Verifica se existe
      final existeResult = await existe(id);
      final credencialExiste = existeResult.fold((_) => false, (e) => e);

      if (!credencialExiste) {
        return Left(NaoEncontradoFailure.credencialNaoEncontrada());
      }

      await databaseService.excluir(
        DatabaseConstants.tabelaCredenciais,
        "${DatabaseConstants.colCredencialId} = '$id'",
      );

      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao excluir credencial: $e',
          codigo: 'DB_DELETE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> contarTodas() async {
    try {
      final query =
          '''
        SELECT COUNT(*) as total FROM ${DatabaseConstants.tabelaCredenciais}
      ''';

      final result = await databaseService.consultar(query);
      final total = result.first['total'] as int;

      return Right(total);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao contar credenciais: $e',
          codigo: 'DB_COUNT_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> existe(String id) async {
    try {
      final query =
          '''
        SELECT COUNT(*) as total FROM ${DatabaseConstants.tabelaCredenciais}
        WHERE ${DatabaseConstants.colCredencialId} = '$id'
      ''';

      final result = await databaseService.consultar(query);
      final total = result.first['total'] as int;

      return Right(total > 0);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao verificar existência: $e',
          codigo: 'DB_CHECK_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> excluirTodas() async {
    try {
      await databaseService.consultar(
        'DELETE FROM ${DatabaseConstants.tabelaCredenciais}',
      );
      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao excluir todas as credenciais: $e',
          codigo: 'DB_DELETE_ALL_ERROR',
        ),
      );
    }
  }
}
