import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/domain/repositories/i_chave_ssh_repository.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class BuscarChaveSSHPorIdUseCase {
  final IChaveSSHRepository repository;

  BuscarChaveSSHPorIdUseCase(this.repository);

  Future<Either<Failure, ChaveSSH>> call(String id) async {
    return await repository.buscarPorId(id);
  }
}
