import 'package:cofre_de_senhas/domain/entities/senha_mestra.dart';
import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/core/errors/failures.dart';
import 'package:dartz/dartz.dart';

/// Caso de Uso: Criar Senha Mestra
///
/// Responsabilidade: Criar a senha mestra inicial do cofre
///
/// Regras de Negócio:
/// - Só pode ser executado se não houver senha configurada
/// - Senha deve ter no mínimo 6 caracteres
/// - Gera hash da senha antes de armazenar
class CriarSenhaMestraUseCase {
  final ISenhaMestraRepository repository;
  final ICriptografiaService criptografiaService;

  CriarSenhaMestraUseCase({
    required this.repository,
    required this.criptografiaService,
  });

  /// Executa o caso de uso
  ///
  /// Parâmetros:
  /// - [senha]: Senha mestra a ser criada
  ///
  /// Retorna:
  /// - Right(Unit): Senha criada com sucesso
  /// - Left(Failure): Senha já existe ou validação falhou
  Future<Either<Failure, Unit>> call(String senha) async {
    // Valida se já existe senha configurada
    final existeResult = await repository.existeSenhaMestra();

    final jaExiste = existeResult.fold((failure) => false, (existe) => existe);

    if (jaExiste) {
      return const Left(
        ValidacaoFailure(
          mensagem: 'Já existe uma senha mestra configurada',
          codigo: 'AUTH_PASSWORD_ALREADY_EXISTS',
        ),
      );
    }

    // Valida a senha
    final validacaoResult = _validarSenha(senha);
    if (validacaoResult != null) {
      return Left(validacaoResult);
    }

    // Gera o hash da senha
    final hash = criptografiaService.gerarHash(senha);

    // Cria a entidade SenhaMestra
    final senhaMestra = SenhaMestra.nova(hashSenha: hash);

    // Salva no repositório
    return await repository.salvarSenhaMestra(senhaMestra);
  }

  /// Valida os requisitos da senha
  Failure? _validarSenha(String senha) {
    if (senha.isEmpty) {
      return const ValidacaoFailure(
        mensagem: 'A senha não pode estar vazia',
        codigo: 'VALIDATION_SENHA_EMPTY',
      );
    }

    if (senha.length < 6) {
      return const ValidacaoFailure(
        mensagem: 'A senha deve ter no mínimo 6 caracteres',
        codigo: 'VALIDATION_SENHA_TOO_SHORT',
      );
    }

    if (senha.length > 128) {
      return const ValidacaoFailure(
        mensagem: 'A senha deve ter no máximo 128 caracteres',
        codigo: 'VALIDATION_SENHA_TOO_LONG',
      );
    }

    // Verifica se tem apenas espaços
    if (senha.trim().isEmpty) {
      return const ValidacaoFailure(
        mensagem: 'A senha não pode conter apenas espaços',
        codigo: 'VALIDATION_SENHA_ONLY_SPACES',
      );
    }

    return null;
  }
}
