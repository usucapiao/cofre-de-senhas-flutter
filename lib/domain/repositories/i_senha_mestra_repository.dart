import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Interface do Repositório de Senha Mestra
///
/// Define o contrato para operações de persistência da senha mestra.
/// Segue os princípios:
/// - Dependency Inversion (SOLID): Domínio não depende de implementações
/// - Interface Segregation (SOLID): Interface coesa e específica
/// - Single Responsibility: Apenas operações relacionadas à senha mestra
///
/// Usa `Either<Failure, T>` para retornar sucesso ou falha de forma funcional
/// Left = Falha, Right = Sucesso
abstract class ISenhaMestraRepository {
  /// Obtém a senha mestra armazenada
  ///
  /// Retorna a senha mestra configurada no sistema.
  /// Se nenhuma senha foi configurada, retorna NaoEncontradoFailure.
  ///
  /// Retorna:
  /// - Right(SenhaMestra): Senha mestra encontrada
  /// - Left(Failure): Erro ao buscar ou senha não encontrada
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.obterSenhaMestra();
  /// result.fold(
  ///   (failure) => print('Senha mestra não configurada'),
  ///   (senha) => print('Senha configurada em ${senha.dataCriacao}'),
  /// );
  /// ```
  Future<Either<Failure, SenhaMestra>> obterSenhaMestra();

  /// Salva a senha mestra no repositório
  ///
  /// Esta operação deve ser usada apenas na primeira configuração
  /// ou ao redefinir completamente a senha mestra.
  ///
  /// ATENÇÃO: Salvar uma nova senha mestra pode invalidar todos os
  /// dados criptografados existentes!
  ///
  /// Parâmetros:
  /// - [senhaMestra]: Senha mestra a ser salva
  ///
  /// Retorna:
  /// - Right(Unit): Senha salva com sucesso
  /// - Left(Failure): Erro ao salvar senha
  ///
  /// Exemplo:
  /// ```dart
  /// final senhaMestra = SenhaMestra.nova(hashSenha: hashCalculado);
  ///
  /// final result = await repository.salvarSenhaMestra(senhaMestra);
  /// result.fold(
  ///   (failure) => print('Erro ao salvar senha mestra'),
  ///   (_) => print('Senha mestra configurada com sucesso'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> salvarSenhaMestra(SenhaMestra senhaMestra);

  /// Verifica se existe uma senha mestra configurada
  ///
  /// Útil para determinar se é o primeiro acesso ao aplicativo
  /// ou se a senha já foi configurada anteriormente.
  ///
  /// Retorna:
  /// - Right(bool): true se existe, false caso contrário
  /// - Left(Failure): Erro ao verificar
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.existeSenhaMestra();
  /// result.fold(
  ///   (failure) => print('Erro ao verificar'),
  ///   (existe) {
  ///     if (existe) {
  ///       mostrarTelaLogin();
  ///     } else {
  ///       mostrarTelaCriarSenha();
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, bool>> existeSenhaMestra();

  /// Redefine a senha mestra
  ///
  /// ATENÇÃO: Esta operação apagará TODOS os dados do cofre!
  /// Deve ser usada apenas quando o usuário esqueceu a senha e
  /// aceita perder todos os dados armazenados.
  ///
  /// Parâmetros:
  /// - [novaSenhaMestra]: Nova senha mestra a ser configurada
  ///
  /// Retorna:
  /// - Right(Unit): Senha redefinida com sucesso
  /// - Left(Failure): Erro ao redefinir senha
  ///
  /// Exemplo:
  /// ```dart
  /// // Usuário confirma que aceita perder todos os dados
  /// final novaSenha = SenhaMestra.nova(hashSenha: novoHash);
  ///
  /// final result = await repository.redefinirSenhaMestra(novaSenha);
  /// result.fold(
  ///   (failure) => print('Erro ao redefinir senha'),
  ///   (_) => print('Senha redefinida. Todos os dados foram apagados.'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> redefinirSenhaMestra(
    SenhaMestra novaSenhaMestra,
  );

  /// Atualiza a senha mestra existente
  ///
  /// Diferente de redefinir, esta operação mantém os dados existentes,
  /// mas requer a senha atual para confirmação.
  /// Os dados precisarão ser re-criptografados com a nova senha.
  ///
  /// Parâmetros:
  /// - [senhaMestraAtualizada]: Senha mestra com dados atualizados
  ///
  /// Retorna:
  /// - Right(Unit): Senha atualizada com sucesso
  /// - Left(Failure): Erro ao atualizar senha
  ///
  /// Exemplo:
  /// ```dart
  /// final senhaAtualizada = senhaAtual.atualizarHash(novoHash);
  ///
  /// final result = await repository.atualizarSenhaMestra(senhaAtualizada);
  /// result.fold(
  ///   (failure) => print('Erro ao atualizar senha'),
  ///   (_) => print('Senha atualizada com sucesso'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> atualizarSenhaMestra(
    SenhaMestra senhaMestraAtualizada,
  );

  /// Registra uma tentativa de login bem-sucedida
  ///
  /// Atualiza os dados da senha mestra para refletir o acesso:
  /// - Reseta o contador de tentativas falhas
  /// - Atualiza a data do último acesso
  ///
  /// Retorna:
  /// - Right(Unit): Acesso registrado com sucesso
  /// - Left(Failure): Erro ao registrar acesso
  ///
  /// Exemplo:
  /// ```dart
  /// // Após validar senha com sucesso
  /// final result = await repository.registrarAcessoSucesso();
  /// result.fold(
  ///   (failure) => print('Erro ao registrar acesso'),
  ///   (_) => print('Acesso registrado'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> registrarAcessoSucesso();

  /// Registra uma tentativa de login com falha
  ///
  /// Incrementa o contador de tentativas falhas.
  /// Pode resultar em bloqueio se atingir o limite máximo.
  ///
  /// Retorna:
  /// - Right(int): Número de tentativas falhas após o registro
  /// - Left(Failure): Erro ao registrar tentativa
  ///
  /// Exemplo:
  /// ```dart
  /// // Após validar senha e detectar senha incorreta
  /// final result = await repository.registrarTentativaFalha();
  /// result.fold(
  ///   (failure) => print('Erro ao registrar falha'),
  ///   (tentativas) {
  ///     print('$tentativas tentativas falhas');
  ///     if (tentativas >= 5) {
  ///       bloquearAcesso();
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, int>> registrarTentativaFalha();

  /// Reseta o contador de tentativas falhas
  ///
  /// Usado quando o usuário consegue autenticar com sucesso
  /// ou quando um administrador decide desbloquear.
  ///
  /// Retorna:
  /// - Right(Unit): Contador resetado com sucesso
  /// - Left(Failure): Erro ao resetar contador
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.resetarTentativasFalhas();
  /// result.fold(
  ///   (failure) => print('Erro ao resetar'),
  ///   (_) => print('Contador resetado'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> resetarTentativasFalhas();

  /// Verifica se a conta está bloqueada por excesso de tentativas
  ///
  /// Retorna:
  /// - Right(bool): true se bloqueada, false caso contrário
  /// - Left(Failure): Erro ao verificar
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.estaBloqueada();
  /// result.fold(
  ///   (failure) => print('Erro ao verificar bloqueio'),
  ///   (bloqueada) {
  ///     if (bloqueada) {
  ///       mostrarMensagemBloqueio();
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, bool>> estaBloqueada();

  /// Obtém o número de tentativas falhas restantes antes do bloqueio
  ///
  /// Retorna:
  /// - Right(int): Número de tentativas restantes
  /// - Left(Failure): Erro ao verificar
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.obterTentativasRestantes();
  /// result.fold(
  ///   (failure) => print('Erro ao verificar'),
  ///   (restantes) {
  ///     if (restantes <= 2) {
  ///       mostrarAviso('Restam $restantes tentativas');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, int>> obterTentativasRestantes();

  /// Obtém informações sobre a segurança da senha mestra
  ///
  /// Retorna dados como:
  /// - Dias desde a criação
  /// - Dias desde a última modificação
  /// - Nível de segurança (alta, média, baixa)
  /// - Se deve ser trocada
  ///
  /// Retorna:
  /// - Right(`Map<String, dynamic>`): Informações de segurança
  /// - Left(Failure): Erro ao obter informações
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.obterInformacoesSeguranca();
  /// result.fold(
  ///   (failure) => print('Erro ao obter informações'),
  ///   (info) {
  ///     print('Nível: ${info['nivel']}');
  ///     print('Deve trocar: ${info['deveTrocar']}');
  ///     print('Dias desde criação: ${info['diasDesdeCriacao']}');
  ///   },
  /// );
  /// ```
  Future<Either<Failure, Map<String, dynamic>>> obterInformacoesSeguranca();

  /// Valida se o hash fornecido corresponde à senha mestra armazenada
  ///
  /// Esta é uma operação crítica de segurança.
  /// Não expõe o hash armazenado, apenas valida se corresponde.
  ///
  /// Parâmetros:
  /// - [hashParaValidar]: Hash a ser comparado com o armazenado
  ///
  /// Retorna:
  /// - Right(bool): true se válido, false caso contrário
  /// - Left(Failure): Erro ao validar
  ///
  /// Exemplo:
  /// ```dart
  /// final hashDigitado = servicoCripto.gerarHash(senhaDigitada);
  ///
  /// final result = await repository.validarHash(hashDigitado);
  /// result.fold(
  ///   (failure) => print('Erro ao validar'),
  ///   (valido) {
  ///     if (valido) {
  ///       permitirAcesso();
  ///     } else {
  ///       negarAcesso();
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, bool>> validarHash(String hashParaValidar);

  /// Obtém a data da última modificação da senha
  ///
  /// Retorna:
  /// - Right(DateTime?): Data da última modificação (null se nunca modificada)
  /// - Left(Failure): Erro ao obter data
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.obterDataUltimaModificacao();
  /// result.fold(
  ///   (failure) => print('Erro ao obter data'),
  ///   (data) {
  ///     if (data != null) {
  ///       print('Última modificação: $data');
  ///     } else {
  ///       print('Senha nunca foi modificada');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, DateTime?>> obterDataUltimaModificacao();

  /// Obtém a data do último acesso bem-sucedido
  ///
  /// Retorna:
  /// - Right(DateTime?): Data do último acesso (null se nunca acessou)
  /// - Left(Failure): Erro ao obter data
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.obterDataUltimoAcesso();
  /// result.fold(
  ///   (failure) => print('Erro ao obter data'),
  ///   (data) {
  ///     if (data != null) {
  ///       final dias = DateTime.now().difference(data).inDays;
  ///       print('Último acesso há $dias dias');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Either<Failure, DateTime?>> obterDataUltimoAcesso();

  /// Remove completamente a senha mestra do repositório
  ///
  /// ATENÇÃO: Esta operação é irreversível e apagará a senha mestra!
  /// Deve ser usada apenas em casos de reset completo do aplicativo.
  /// Todos os dados criptografados se tornarão inacessíveis.
  ///
  /// Retorna:
  /// - Right(Unit): Senha removida com sucesso
  /// - Left(Failure): Erro ao remover senha
  ///
  /// Exemplo:
  /// ```dart
  /// // Usuário confirma reset completo do aplicativo
  /// final result = await repository.removerSenhaMestra();
  /// result.fold(
  ///   (failure) => print('Erro ao remover senha'),
  ///   (_) => print('Senha mestra removida. App resetado.'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> removerSenhaMestra();

  /// Cria um backup criptografado da senha mestra
  ///
  /// Útil para recuperação em caso de problemas.
  /// O backup é criptografado e deve ser armazenado com segurança.
  ///
  /// Retorna:
  /// - Right(String): String criptografada com o backup
  /// - Left(Failure): Erro ao criar backup
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await repository.criarBackup();
  /// result.fold(
  ///   (failure) => print('Erro ao criar backup'),
  ///   (backup) => salvarBackupSeguro(backup),
  /// );
  /// ```
  Future<Either<Failure, String>> criarBackup();

  /// Restaura a senha mestra de um backup
  ///
  /// ATENÇÃO: Sobrescreverá a senha mestra atual!
  ///
  /// Parâmetros:
  /// - [backupCriptografado]: String do backup a ser restaurado
  ///
  /// Retorna:
  /// - Right(Unit): Backup restaurado com sucesso
  /// - Left(Failure): Erro ao restaurar ou backup inválido
  ///
  /// Exemplo:
  /// ```dart
  /// final backup = await lerBackupSeguro();
  ///
  /// final result = await repository.restaurarDeBackup(backup);
  /// result.fold(
  ///   (failure) => print('Erro ao restaurar backup'),
  ///   (_) => print('Backup restaurado com sucesso'),
  /// );
  /// ```
  Future<Either<Failure, Unit>> restaurarDeBackup(String backupCriptografado);
}
