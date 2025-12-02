import 'package:flutter/foundation.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/autenticar_usuario_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/criar_senha_mestra_usecase.dart';
import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/services/autenticacao/i_autenticacao_service.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';

/// Controller para a tela de login
///
/// Gerencia o estado de autenticação e interações do usuário
class LoginController extends ChangeNotifier {
  final AutenticarUsuarioUseCase autenticarUseCase;
  final CriarSenhaMestraUseCase criarSenhaMestraUseCase;
  final ISenhaMestraRepository senhaRepository;
  final IAutenticacaoService autenticacaoService;

  LoginController({
    required this.autenticarUseCase,
    required this.criarSenhaMestraUseCase,
    required this.senhaRepository,
    required this.autenticacaoService,
  });

  bool _carregando = false;
  String? _mensagemErro;
  bool _autenticado = false;
  bool _existeSenhaMestra = false;
  int _tentativasRestantes = 5;

  // Getters
  bool get carregando => _carregando;
  String? get mensagemErro => _mensagemErro;
  bool get autenticado => _autenticado;
  bool get existeSenhaMestra => _existeSenhaMestra;
  int get tentativasRestantes => _tentativasRestantes;
  bool get temErro => _mensagemErro != null;

  /// Verifica se já existe senha mestra cadastrada
  Future<void> verificarSenhaMestra() async {
    try {
      debugPrint('[LOGIN_CONTROLLER] Verificando senha mestra...');

      // Garante que o banco está inicializado
      debugPrint('[LOGIN_CONTROLLER] Inicializando banco se necessário...');
      try {
        await getIt<IDatabaseService>().inicializar().timeout(
          const Duration(seconds: 10), // Aumentado para 10 segundos
        );
        debugPrint('[LOGIN_CONTROLLER] Banco pronto!');
      } catch (timeoutError) {
        debugPrint(
          '[LOGIN_CONTROLLER] Timeout ao inicializar banco: $timeoutError',
        );
        // Continua sem banco - assume modo criação
        _existeSenhaMestra = false;
        notifyListeners();
        return;
      }

      debugPrint('[LOGIN_CONTROLLER] Consultando repositório...');
      final resultado = await senhaRepository.existeSenhaMestra().timeout(
        const Duration(seconds: 5), // Aumentado para 5 segundos
      );

      resultado.fold(
        (failure) {
          debugPrint(
            '[LOGIN_CONTROLLER] Erro ao verificar: ${failure.mensagem}',
          );
          _existeSenhaMestra = false;
        },
        (existe) {
          debugPrint('[LOGIN_CONTROLLER] Senha mestra existe: $existe');
          _existeSenhaMestra = existe;
        },
      );
    } catch (e) {
      debugPrint('[LOGIN_CONTROLLER] Erro exceção: $e');
      _existeSenhaMestra = false;
    }
    notifyListeners();
  }

  /// Realiza o login com a senha fornecida
  Future<bool> login(String senha) async {
    _carregando = true;
    _mensagemErro = null;
    notifyListeners();

    // Atualiza tentativas restantes antes de tentar
    await _atualizarTentativasRestantes();

    final result = await autenticarUseCase(senha);

    return result.fold(
      (failure) {
        _mensagemErro = failure.mensagem;
        _autenticado = false;
        _carregando = false;
        notifyListeners();

        // Atualiza tentativas restantes após falha
        _atualizarTentativasRestantes();

        return false;
      },
      (sucesso) {
        if (sucesso) {
          _mensagemErro = null;
          _autenticado = true;
          _tentativasRestantes = 5; // Reset tentativas após sucesso

          // Inicia timer de bloqueio automático (5 minutos)
          autenticacaoService.iniciarTimerBloqueio(5);
        } else {
          _mensagemErro = 'Senha incorreta. Tente novamente.';
          _autenticado = false;

          // Atualiza tentativas restantes
          _atualizarTentativasRestantes();
        }

        _carregando = false;
        notifyListeners();
        return sucesso;
      },
    );
  }

  /// Cria a senha mestra inicial
  Future<bool> criarSenhaMestra(String senha, String confirmacao) async {
    _carregando = true;
    _mensagemErro = null;
    notifyListeners();

    // Validações básicas
    if (senha.isEmpty) {
      _mensagemErro = 'A senha não pode estar vazia';
      _carregando = false;
      notifyListeners();
      return false;
    }

    if (senha != confirmacao) {
      _mensagemErro = 'As senhas não conferem';
      _carregando = false;
      notifyListeners();
      return false;
    }

    if (senha.length < 8) {
      _mensagemErro = 'A senha deve ter no mínimo 8 caracteres';
      _carregando = false;
      notifyListeners();
      return false;
    }

    final result = await criarSenhaMestraUseCase(senha);

    return result.fold(
      (failure) {
        _mensagemErro = failure.mensagem;
        _carregando = false;
        notifyListeners();
        return false;
      },
      (_) {
        _mensagemErro = null;
        _existeSenhaMestra = true;
        _carregando = false;
        notifyListeners();
        return true;
      },
    );
  }

  /// Realiza o logout
  void logout() {
    _autenticado = false;
    _mensagemErro = null;
    autenticacaoService.bloquear();
    notifyListeners();
  }

  /// Limpa a mensagem de erro
  void limparErro() {
    _mensagemErro = null;
    notifyListeners();
  }

  /// Atualiza o número de tentativas restantes
  Future<void> _atualizarTentativasRestantes() async {
    final result = await senhaRepository.obterTentativasRestantes();

    result.fold(
      (_) => _tentativasRestantes = 0,
      (tentativas) => _tentativasRestantes = tentativas,
    );
  }

  @override
  void dispose() {
    autenticacaoService.resetarTimer();
    super.dispose();
  }
}
