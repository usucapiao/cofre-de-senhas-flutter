import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class PesquisarChaveSSHUseCase {
  final IChaveSSHRepository repository;

  PesquisarChaveSSHUseCase(this.repository);

  Future<Either<Failure, List<ChaveSSH>>> call(String termo) async {
    if (termo.trim().isEmpty) {
      return await repository.listarTodas();
    }
    return await repository.pesquisar(termo);
  }
}
