import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Interface do Repositório de Credenciais
/// Usa `Either<Failure, T>` para retornar sucesso ou falha de forma funcional
/// Left = Falha, Right = Sucesso
abstract class ICredencialRepository {
  /// Lista todas as credenciais armazenadas
  ///
  /// Retorna:
  /// - `Right(List<Credencial>)`: Lista de credenciais (pode ser vazia)
  /// - `Left(Failure)`: Erro ao buscar credenciais
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.listarTodas();
  /// result.fold(
  ///   (failure) => print('Erro: ${failure.mensagem}'),
  ///   (credenciais) => print('${credenciais.length} credenciais encontradas'),
  /// );
  /// ```
  Future<Either<Failure, List<Credencial>>> listarTodas();

  /// Busca uma credencial específica por ID
  ///
  /// Parâmetros:
  /// - [id]: Identificador único da credencial
  ///
  /// Retorna:
  /// - Right(Credencial): Credencial encontrada
  /// - Left(Failure): Erro ao buscar ou credencial não encontrada
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.buscarPorId('123');
  /// result.fold(
  ///   (failure) => print('Credencial não encontrada'),
  ///   (credencial) => print('Encontrada: ${credencial.nome}'),
  /// );
  /// ```
  Future<Either<Failure, Credencial>> buscarPorId(String id);

  /// Pesquisa credenciais por termo de busca
  ///
  /// Busca em campos: nome, login e email
  /// A busca é case-insensitive
  ///
  /// Parâmetros:
  /// - [termo]: Termo a ser buscado (pode ser vazio para retornar todas)
  ///
  /// Retorna:
  /// - `Right(List<Credencial>)`: Lista de credenciais que correspondem ao termo
  /// - `Left(Failure)`: Erro ao realizar busca
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.pesquisar('gmail');
  /// result.fold(
  ///   (failure) => print('Erro na busca'),
  ///   (credenciais) => print('${credenciais.length} resultados'),
  /// );
  /// ```
  Future<Either<Failure, List<Credencial>>> pesquisar(String termo);

  /// Adiciona uma nova credencial ao repositório
  ///
  /// A credencial deve ter todos os campos obrigatórios preenchidos.
  /// O ID da credencial será gerado automaticamente se não fornecido.
  ///
  /// Parâmetros:
  /// - [credencial]: Credencial a ser adicionada
  ///
  /// Retorna:
  /// - Right(Unit): Credencial adicionada com sucesso
  /// - Left(Failure): Erro ao adicionar credencial
  ///
  /// Exemplo:
  /// ```dart
  /// final credencial = Credencial.nova(
  ///   nome: 'Gmail',
  ///   login: 'user@gmail.com',
  ///   email: 'user@gmail.com',
  ///   senha: 'senha123',
  /// );
  ///
  /// final result = await repository.adicionar(credencial);
  /// result.fold(
  ///   (failure) => print('Erro ao adicionar'),
  ///   (_) => print('Credencial adicionada com sucesso'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> adicionar(Credencial credencial);

  /// Atualiza uma credencial existente
  ///
  /// A credencial deve existir no repositório (identificada pelo ID).
  /// A data de modificação será atualizada automaticamente.
  ///
  /// Parâmetros:
  /// - [credencial]: Credencial com dados atualizados
  ///
  /// Retorna:
  /// - Right(Unit): Credencial atualizada com sucesso
  /// - Left(Failure): Erro ao atualizar ou credencial não encontrada
  ///
  /// Exemplo:
  /// ```dart
  /// final credencialAtualizada = credencial.copyWith(
  ///   senha: 'novaSenha456',
  /// );
  ///
  /// final result = await repository.atualizar(credencialAtualizada);
  /// result.fold(
  ///   (failure) => print('Erro ao atualizar'),
  ///   (_) => print('Credencial atualizada com sucesso'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> atualizar(Credencial credencial);

  /// Exclui uma credencial do repositório
  ///
  /// A operação é irreversível. A credencial será removida permanentemente.
  ///
  /// Parâmetros:
  /// - [id]: ID da credencial a ser excluída
  ///
  /// Retorna:
  /// - Right(Unit): Credencial excluída com sucesso
  /// - Left(Failure): Erro ao excluir ou credencial não encontrada
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.excluir('123');
  /// result.fold(
  ///   (failure) => print('Erro ao excluir'),
  ///   (_) => print('Credencial excluída com sucesso'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> excluir(String id);

  /// Conta o número total de credenciais armazenadas
  ///
  /// Retorna:
  /// - Right(int): Quantidade de credenciais
  /// - Left(Failure): Erro ao contar credenciais
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.contarTodas();
  /// result.fold(
  ///   (failure) => print('Erro ao contar'),
  ///   (total) => print('Total: $total credenciais'),
  /// );
  /// ```
  Future<Either<Failure, int>> contarTodas();

  /// Verifica se existe uma credencial com o ID fornecido
  ///
  /// Parâmetros:
  /// - [id]: ID da credencial a verificar
  ///
  /// Retorna:
  /// - Right(bool): true se existe, false caso contrário
  /// - Left(Failure): Erro ao verificar
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.existe('123');
  /// result.fold(
  ///   (failure) => print('Erro ao verificar'),
  ///   (existe) {
  ///     if (existe) {
  ///       print('Credencial já existe');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, bool>> existe(String id);

  /// Exclui todas as credenciais do repositório
  ///
  /// ATENÇÃO: Esta operação é irreversível e apagará todas as credenciais!
  /// Deve ser usada apenas em casos de reset completo ou redefinição de senha mestra.
  ///
  /// Retorna:
  /// - Right(Unit): Todas as credenciais foram excluídas com sucesso
  /// - Left(Failure): Erro ao excluir credenciais
  ///
  /// Exemplo:
  /// ```dart
  /// // Usuário confirma redefinição de senha mestra
  /// final result = await repository.excluirTodas();
  /// result.fold(
  ///   (failure) => print('Erro ao excluir credenciais'),
  ///   (_) => print('Todas as credenciais foram removidas'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> excluirTodas();
}
