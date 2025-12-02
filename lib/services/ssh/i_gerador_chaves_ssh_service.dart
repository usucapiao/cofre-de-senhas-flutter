import 'package:cofre_de_senhas/domain/entities/par_chaves_ssh.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

abstract class IGeradorChavesSSHService {
  /// Gera um par de chaves SSH (Pública e Privada)
  ///
  /// Retorna:
  /// - Right(ParChavesSSH): O par de chaves gerado
  /// - Left(Failure): Erro na geração
  Future<Either<Failure, ParChavesSSH>> gerarChaves({
    String tipo = 'RSA',
    int bits = 2048,
    String comentario = '',
  });
}
