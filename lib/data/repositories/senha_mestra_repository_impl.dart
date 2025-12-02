import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';
import 'package:cofre_de_senhas/data/models/senha_mestra_model.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/core/constants/database_constants.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Implementação do repositório de senha mestra
class SenhaMestraRepositoryImpl implements ISenhaMestraRepository {
  final IDatabaseService databaseService;

  SenhaMestraRepositoryImpl({required this.databaseService});

  @override
  Future<Either<Failure, SenhaMestra>> obterSenhaMestra() async {
    try {
      final query =
          '''
        SELECT * FROM ${DatabaseConstants.tabelaSenhaMestra}
        ORDER BY ${DatabaseConstants.colSenhaId} DESC
        LIMIT 1
      ''';

      final result = await databaseService.consultar(query);

      if (result.isEmpty) {
        return Left(NaoEncontradoFailure.senhaMestraNaoEncontrada());
      }

      final model = SenhaMestraModel.fromMap(result.first);
      return Right(model.toEntity());
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao obter senha mestra: $e',
          codigo: 'DB_GET_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> salvarSenhaMestra(
    SenhaMestra senhaMestra,
  ) async {
    try {
      final model = SenhaMestraModel.fromEntity(senhaMestra);
      await databaseService.inserir(
        DatabaseConstants.tabelaSenhaMestra,
        model.toMap(),
      );
      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao salvar senha mestra: $e',
          codigo: 'DB_INSERT_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> existeSenhaMestra() async {
    try {
      final query =
          '''
        SELECT COUNT(*) as total FROM ${DatabaseConstants.tabelaSenhaMestra}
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
  Future<Either<Failure, Unit>> redefinirSenhaMestra(
    SenhaMestra novaSenhaMestra,
  ) async {
    try {
      // Exclui a senha antiga
      await databaseService.consultar(
        'DELETE FROM ${DatabaseConstants.tabelaSenhaMestra}',
      );

      // Salva a nova
      return await salvarSenhaMestra(novaSenhaMestra);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao redefinir senha mestra: $e',
          codigo: 'DB_RESET_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> atualizarSenhaMestra(
    SenhaMestra senhaMestraAtualizada,
  ) async {
    try {
      final senhaAtual = await obterSenhaMestra();

      return senhaAtual.fold((failure) => Left(failure), (senha) async {
        final model = SenhaMestraModel.fromEntity(senhaMestraAtualizada);
        final updateData = model.toUpdateMap();

        // Atualiza o primeiro (e único) registro
        await databaseService.consultar('''
          UPDATE ${DatabaseConstants.tabelaSenhaMestra}
          SET ${updateData.entries.map((e) => '${e.key} = "${e.value}"').join(', ')}
          WHERE ${DatabaseConstants.colSenhaId} = (
            SELECT ${DatabaseConstants.colSenhaId} 
            FROM ${DatabaseConstants.tabelaSenhaMestra} 
            LIMIT 1
          )
          ''');

        return const Right(unit);
      });
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao atualizar senha mestra: $e',
          codigo: 'DB_UPDATE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> registrarAcessoSucesso() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold((failure) => Left(failure), (senha) async {
        final senhaAtualizada = senha.registrarAcessoSucesso();
        return await atualizarSenhaMestra(senhaAtualizada);
      });
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao registrar acesso: $e',
          codigo: 'DB_UPDATE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> registrarTentativaFalha() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold((failure) => Left(failure), (senha) async {
        final senhaAtualizada = senha.registrarTentativaFalha();
        final updateResult = await atualizarSenhaMestra(senhaAtualizada);

        return updateResult.fold(
          (failure) => Left(failure),
          (_) => Right(senhaAtualizada.tentativasFalhas),
        );
      });
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao registrar tentativa falha: $e',
          codigo: 'DB_UPDATE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> resetarTentativasFalhas() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold((failure) => Left(failure), (senha) async {
        final senhaAtualizada = senha.copyWith(tentativasFalhas: 0);
        return await atualizarSenhaMestra(senhaAtualizada);
      });
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao resetar tentativas: $e',
          codigo: 'DB_UPDATE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> estaBloqueada() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold(
        (failure) => Left(failure),
        (senha) => Right(senha.devBloquear),
      );
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao verificar bloqueio: $e',
          codigo: 'DB_CHECK_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> obterTentativasRestantes() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold(
        (failure) => Left(failure),
        (senha) => Right(senha.tentativasRestantes),
      );
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao obter tentativas restantes: $e',
          codigo: 'DB_CHECK_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>>
  obterInformacoesSeguranca() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold((failure) => Left(failure), (senha) {
        final model = SenhaMestraModel.fromEntity(senha);
        return Right(model.obterEstatisticas());
      });
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao obter informações: $e',
          codigo: 'DB_GET_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> validarHash(String hashParaValidar) async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold(
        (failure) => Left(failure),
        (senha) => Right(senha.hashSenha == hashParaValidar),
      );
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao validar hash: $e',
          codigo: 'DB_CHECK_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, DateTime?>> obterDataUltimaModificacao() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold(
        (failure) => Left(failure),
        (senha) => Right(senha.dataUltimaModificacao),
      );
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao obter data de modificação: $e',
          codigo: 'DB_GET_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, DateTime?>> obterDataUltimoAcesso() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold(
        (failure) => Left(failure),
        (senha) => Right(senha.dataUltimoAcesso),
      );
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao obter data de acesso: $e',
          codigo: 'DB_GET_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> removerSenhaMestra() async {
    try {
      await databaseService.consultar(
        'DELETE FROM ${DatabaseConstants.tabelaSenhaMestra}',
      );
      return const Right(unit);
    } catch (e) {
      return Left(
        DatabaseFailure(
          mensagem: 'Erro ao remover senha mestra: $e',
          codigo: 'DB_DELETE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, String>> criarBackup() async {
    try {
      final senhaResult = await obterSenhaMestra();

      return senhaResult.fold((failure) => Left(failure), (senha) {
        final model = SenhaMestraModel.fromEntity(senha);
        final backupMap = model.criarBackupMetadados();
        // Converte Map para String JSON
        return Right(backupMap.toString());
      });
    } catch (e) {
      return Left(
        ArquivoFailure(
          mensagem: 'Erro ao criar backup: $e',
          codigo: 'BACKUP_CREATE_ERROR',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> restaurarDeBackup(
    String backupCriptografado,
  ) async {
    try {
      // Implementação simplificada - cria senha mestra nova
      // Em produção, você parsearia o backup e restauraria os metadados
      final senhaNova = SenhaMestra.nova(
        hashSenha: '', // Hash vazio - usuário precisará redefinir
      );
      return await salvarSenhaMestra(senhaNova);
    } catch (e) {
      return Left(
        ArquivoFailure(
          mensagem: 'Erro ao restaurar backup: $e',
          codigo: 'BACKUP_RESTORE_ERROR',
        ),
      );
    }
  }
}
