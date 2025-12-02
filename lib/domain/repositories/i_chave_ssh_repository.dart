import 'package:cofre_de_senhas/domain/entities/chave_ssh.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Interface do Repositório de Chaves SSH
abstract class IChaveSSHRepository {
  /// Lista todas as chaves SSH armazenadas
  Future<Either<Failure, List<ChaveSSH>>> listarTodas();

  /// Busca uma chave SSH específica por ID
  Future<Either<Failure, ChaveSSH>> buscarPorId(String id);

  /// Pesquisa chaves SSH por termo de busca (nome, descrição)
  Future<Either<Failure, List<ChaveSSH>>> pesquisar(String termo);

  /// Adiciona uma nova chave SSH
  Future<Either<Failure, Unit>> adicionar(ChaveSSH chave);

  /// Atualiza uma chave SSH existente
  Future<Either<Failure, Unit>> atualizar(ChaveSSH chave);

  /// Exclui uma chave SSH pelo ID
  Future<Either<Failure, Unit>> excluir(String id);

  /// Verifica se existe uma chave com o ID informado
  Future<Either<Failure, bool>> existe(String id);
}
