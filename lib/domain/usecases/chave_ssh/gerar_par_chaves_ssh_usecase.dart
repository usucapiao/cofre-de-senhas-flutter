import 'package:cofre_de_senhas/domain/entities/par_chaves_ssh.dart';
import 'package:cofre_de_senhas/services/ssh/i_gerador_chaves_ssh_service.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class GerarParChavesSSHUseCase {
  final IGeradorChavesSSHService service;

  GerarParChavesSSHUseCase(this.service);

  Future<Either<Failure, ParChavesSSH>> call({
    String tipo = 'RSA',
    int bits = 2048,
    String comentario = '',
  }) async {
    return await service.gerarChaves(
      tipo: tipo,
      bits: bits,
      comentario: comentario,
    );
  }
}
