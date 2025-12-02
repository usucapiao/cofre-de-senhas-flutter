import 'dart:async';
import 'package:cofre_de_senhas/services/autenticacao/i_autenticacao_service.dart';
import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';

/// Implementação do serviço de autenticação
///
/// Gerencia o estado de autenticação do usuário e controla o bloqueio automático
class AutenticacaoServiceImpl implements IAutenticacaoService {
  final ISenhaMestraRepository senhaRepository;
  final ICriptografiaService criptografiaService;

  bool _autenticado = false;
  Timer? _timerBloqueio;

  AutenticacaoServiceImpl({
    required this.senhaRepository,
    required this.criptografiaService,
  });

  @override
  Future<bool> autenticar(String senha) async {
    // Verifica se está bloqueado por tentativas falhas
    final resultBloqueado = await senhaRepository.estaBloqueada();
    final estaBloqueado = resultBloqueado.fold(
      (_) => false,
      (bloqueado) => bloqueado,
    );

    if (estaBloqueado) {
      return false;
    }

    // Busca a senha mestra armazenada
    final resultSenha = await senhaRepository.obterSenhaMestra();

    return resultSenha.fold((_) => false, (senhaMestra) async {
      // Gera o hash da senha fornecida
      final hashSenha = criptografiaService.gerarHash(senha);

      // Valida o hash da senha
      final resultValidacao = await senhaRepository.validarHash(hashSenha);

      return resultValidacao.fold((_) => false, (valido) async {
        if (valido) {
          // Registra acesso bem-sucedido
          await senhaRepository.registrarAcessoSucesso();
          _autenticado = true;
          return true;
        } else {
          // Registra tentativa falha
          await senhaRepository.registrarTentativaFalha();
          _autenticado = false;
          return false;
        }
      });
    });
  }

  @override
  void bloquear() {
    _autenticado = false;
    _timerBloqueio?.cancel();
    _timerBloqueio = null;
  }

  @override
  bool estaAutenticado() {
    return _autenticado;
  }

  @override
  void iniciarTimerBloqueio(int minutos) {
    // Cancela timer existente, se houver
    _timerBloqueio?.cancel();

    // Cria novo timer para bloqueio automático
    _timerBloqueio = Timer(Duration(minutes: minutos), () {
      bloquear();
    });
  }

  @override
  void resetarTimer() {
    _timerBloqueio?.cancel();
    _timerBloqueio = null;
  }
}
