import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Excluir Credencial
///
/// Responsabilidade: Excluir uma credencial do cofre
///
/// Regras de Negócio:
/// - A credencial deve existir
/// - A exclusão é permanente e irreversível
class ExcluirCredencialUseCase {
  final ICredencialRepository repository;

  ExcluirCredencialUseCase(this.repository);

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [id]: ID da credencial a ser excluída
  ///
  /// Retorna:
  /// - Right(Unit): Credencial excluída com sucesso
  /// - Left(Failure): Credencial não encontrada ou erro ao excluir
  Future<Either<Failure, Unit>> call(String id) async {
    // Valida se o ID não está vazio
    if (id.isEmpty) {
      return Left(
        const ValidacaoFailure(
          mensagem: 'ID da credencial não pode ser vazio',
          codigo: 'VALIDATION_ID_REQUIRED',
        ),
      );
    }

    // Verifica se a credencial existe antes de tentar excluir
    final existeResult = await repository.existe(id);

    final existe = existeResult.fold((failure) => false, (existe) => existe);

    if (!existe) {
      return Left(NaoEncontradoFailure.credencialNaoEncontrada());
    }

    // Exclui a credencial
    return await repository.excluir(id);
  }
}
