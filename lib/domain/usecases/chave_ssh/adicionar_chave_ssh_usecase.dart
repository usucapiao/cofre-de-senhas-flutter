import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class AdicionarChaveSSHUseCase {
  final IChaveSSHRepository repository;

  AdicionarChaveSSHUseCase(this.repository);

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
