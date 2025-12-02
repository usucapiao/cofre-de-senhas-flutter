import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class ExcluirChaveSSHUseCase {
  final IChaveSSHRepository repository;

  ExcluirChaveSSHUseCase(this.repository);

  Future<Either<Failure, Unit>> call(String id) async {
    return await repository.excluir(id);
  }
}
