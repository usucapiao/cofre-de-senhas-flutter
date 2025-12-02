import 'package:flutter/material.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/controllers/login_controller.dart';
import 'package:cofre_de_senhas/presentation/widgets/campo_senha_widget.dart';
import 'package:cofre_de_senhas/presentation/widgets/botao_primario_widget.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  late final LoginController _controller;
  final _formKey = GlobalKey<FormState>();
  final _senhaController = TextEditingController();
  final _confirmacaoController = TextEditingController();
  bool _modocriar = false;
  bool _carregandoInicial = true;

  @override
  void initState() {
    super.initState();
    _controller = getIt<LoginController>();
    _controller.addListener(_onControllerChanged);
    _verificarSenhaMestra();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _senhaController.dispose();
    _confirmacaoController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});

      // Se autenticado com sucesso, navega para a tela principal
      if (_controller.autenticado) {
        // Configura a criptografia com a senha fornecida
        configurarCriptografia(_senhaController.text);

        Navigator.of(context).pushReplacementNamed('/principal');
      }
    }
  }

  Future<void> _verificarSenhaMestra() async {
    await _controller.verificarSenhaMestra();
    if (mounted) {
      setState(() {
        _modocriar = !_controller.existeSenhaMestra;
        _carregandoInicial = false;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final senha = _senhaController.text;

    if (_modocriar) {
      final confirmacao = _confirmacaoController.text;
      final sucesso = await _controller.criarSenhaMestra(senha, confirmacao);

      if (sucesso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Senha mestra criada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        // Após criar, faz login automaticamente
        await _controller.login(senha);
      }
    } else {
      await _controller.login(senha);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mostra loading enquanto verifica se existe senha mestra
    if (_carregandoInicial) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_rounded,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Carregando...',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Icon(
                    Icons.lock_rounded,
                    size: 80,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),

                  // Título
                  Text(
                    'Cofre de Senhas',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtítulo
                  Text(
                    _modocriar
                        ? 'Crie sua senha mestra para começar'
                        : 'Suas senhas seguras',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Campo de senha
                  CampoSenhaWidget(
                    controller: _senhaController,
                    labelText: _modocriar ? 'Senha Mestra' : 'Senha',
                    hintText: 'Digite sua senha',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, digite a senha';
                      }
                      if (_modocriar && value.length < 8) {
                        return 'A senha deve ter no mínimo 8 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo de confirmação (apenas no modo criar)
                  if (_modocriar) ...[
                    CampoSenhaWidget(
                      controller: _confirmacaoController,
                      labelText: 'Confirmar Senha',
                      hintText: 'Digite a senha novamente',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor, confirme a senha';
                        }
                        if (value != _senhaController.text) {
                          return 'As senhas não conferem';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Tentativas restantes (apenas no modo login)
                  if (!_modocriar && _controller.tentativasRestantes < 5) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber, color: Colors.orange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${_controller.tentativasRestantes} tentativa(s) restante(s)',
                              style: const TextStyle(color: Colors.orange),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Mensagem de erro
                  if (_controller.temErro) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _controller.mensagemErro ?? 'Erro desconhecido',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            color: Colors.red,
                            onPressed: _controller.limparErro,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Botão de ação
                  BotaoPrimarioWidget(
                    texto: _modocriar ? 'Criar Senha Mestra' : 'Entrar',
                    icone: _modocriar ? Icons.lock_open : Icons.login,
                    carregando: _controller.carregando,
                    onPressed: _handleSubmit,
                  ),
                  const SizedBox(height: 24),

                  // Informações adicionais
                  if (_modocriar) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.3,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Dicas para senha segura:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildDica('Mínimo de 8 caracteres'),
                          _buildDica('Use letras maiúsculas e minúsculas'),
                          _buildDica('Inclua números e símbolos'),
                          _buildDica('Não use informações pessoais'),
                          const SizedBox(height: 8),
                          Text(
                            '⚠️ Importante: Não esqueça esta senha! Ela é necessária para acessar todas as suas credenciais.',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDica(String texto) {
    return Padding(
      padding: const EdgeInsets.only(left: 28, bottom: 4),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
