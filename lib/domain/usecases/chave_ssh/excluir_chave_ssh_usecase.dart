import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de uso para excluir uma chave SSH.
class ExcluirChaveSSHUseCase {
  final IChaveSSHRepository repository;

  ExcluirChaveSSHUseCase(this.repository);

  /// Remove a chave SSH identificada pelo [id].
  Future<Either<Failure, Unit>> call(String id) async {
    return await repository.excluir(id);
  }
}
