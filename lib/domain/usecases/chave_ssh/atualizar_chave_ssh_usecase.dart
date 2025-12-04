import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de uso para atualizar uma chave SSH existente.
///
/// Valida os dados antes de atualizar no repositório.
class AtualizarChaveSSHUseCase {
  final IChaveSSHRepository repository;

  AtualizarChaveSSHUseCase(this.repository);

  /// Executa a atualização da chave SSH.
  Future<Either<Failure, Unit>> call(ChaveSSH chave) async {
    if (!chave.isValida) {
      return const Left(ValidacaoFailure(
        mensagem: 'Dados da chave SSH inválidos',
        codigo: 'VALIDATION_INVALID_SSH_KEY',
      ));
    }

    return await repository.atualizar(chave);
  }
}
