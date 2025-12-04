import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de uso para adicionar uma nova chave SSH.
///
/// Valida os dados da chave antes de persistir.
class AdicionarChaveSSHUseCase {
  final IChaveSSHRepository repository;

  AdicionarChaveSSHUseCase(this.repository);

  /// Executa a adição da chave SSH.
  ///
  /// Retorna [Unit] em caso de sucesso ou [Failure] em caso de erro.
  Future<Either<Failure, Unit>> call(ChaveSSH chave) async {
    if (!chave.isValida) {
      return const Left(ValidacaoFailure(
        mensagem: 'Dados da chave SSH inválidos',
        codigo: 'VALIDATION_INVALID_SSH_KEY',
      ));
    }

    if (!chave.temNome) {
      return Left(const ValidacaoFailure(
        mensagem: 'O campo Nome é obrigatório',
        codigo: 'VALIDATION_NOME_REQUIRED',
      ));
    }

    return await repository.adicionar(chave);
  }
}
