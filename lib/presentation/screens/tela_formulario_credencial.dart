import 'package:flutter/material.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/controllers/credencial_controller.dart';
import 'package:cofre_de_senhas/presentation/widgets/campo_senha_widget.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';
import 'dart:math';

class TelaFormularioCredencial extends StatefulWidget {
  final String? credencialId;

  const TelaFormularioCredencial({super.key, this.credencialId});

  @override
  State<TelaFormularioCredencial> createState() =>
      _TelaFormularioCredencialState();
}

class _TelaFormularioCredencialState extends State<TelaFormularioCredencial> {
  late final CredencialController _controller;
  final _formKey = GlobalKey<FormState>();

  // Controllers dos campos
  final _nomeController = TextEditingController();
  final _loginController = TextEditingController();
  final _senhaController = TextEditingController();
  final _emailController = TextEditingController();
  final _notasController = TextEditingController();

  bool _carregando = false;

  bool get _isEdicao => widget.credencialId != null;

  @override
  void initState() {
    super.initState();
    _controller = getIt<CredencialController>();

    if (_isEdicao) {
      _carregarCredencial();
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _loginController.dispose();
    _senhaController.dispose();
    _emailController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _carregarCredencial() async {
    setState(() => _carregando = true);

    // Busca a credencial pelo ID
    await _controller.carregarCredenciais();

    final credencial = _controller.credenciais.firstWhere(
      (c) => c.id == widget.credencialId,
      orElse: () => throw Exception('Credencial não encontrada'),
    );

    // Preenche os campos
    _nomeController.text = credencial.nome;
    _loginController.text = credencial.login;
    _senhaController.text = credencial.senha;
    _emailController.text = credencial.email;
    _notasController.text = credencial.notas;

    setState(() => _carregando = false);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _carregando = true);

    try {
      if (_isEdicao) {
        // Atualizar credencial existente
        final credencialAtual = _controller.credenciais.firstWhere(
          (c) => c.id == widget.credencialId,
        );

        final credencialAtualizada = credencialAtual.copyWith(
          nome: _nomeController.text.trim(),
          login: _loginController.text.trim(),
          senha: _senhaController.text,
          email: _emailController.text.trim(),
          notas: _notasController.text.trim(),
        );

        await _controller.atualizarCredencial(credencialAtualizada);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Credencial atualizada com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        // Criar nova credencial
        final novaCredencial = Credencial.nova(
          nome: _nomeController.text.trim(),
          login: _loginController.text.trim(),
          senha: _senhaController.text,
          email: _emailController.text.trim(),
          notas: _notasController.text.trim(),
        );

        await _controller.adicionarCredencial(novaCredencial);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Credencial criada com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  void _gerarSenhaAleatoria() {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()_+-=[]{}|;:,.<>?';
    final random = Random.secure();
    final senha = List.generate(
      16,
      (index) => chars[random.nextInt(chars.length)],
    ).join();

    _senhaController.text = senha;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Senha forte gerada!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdicao ? 'Editar Credencial' : 'Nova Credencial'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Nome
                    TextFormField(
                      controller: _nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome *',
                        hintText: 'Ex: GitHub, Gmail, Netflix',
                        prefixIcon: Icon(Icons.label),
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, digite o nome';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Login/Usuário
                    TextFormField(
                      controller: _loginController,
                      decoration: const InputDecoration(
                        labelText: 'Login/Usuário *',
                        hintText: 'Ex: usuario@email.com',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, digite o login';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Email
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email *',
                        hintText: 'email@exemplo.com',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor, digite o email';
                        }
                        final emailRegex = RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        );
                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Digite um email válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Senha com botão de gerar
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CampoSenhaWidget(
                            controller: _senhaController,
                            labelText: 'Senha *',
                            hintText: 'Digite ou gere uma senha forte',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Por favor, digite a senha';
                              }
                              if (value.length < 6) {
                                return 'A senha deve ter no mínimo 6 caracteres';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: IconButton(
                            onPressed: _gerarSenhaAleatoria,
                            icon: const Icon(Icons.refresh),
                            tooltip: 'Gerar senha forte',
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              foregroundColor:
                                  theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Notas (opcional)
                    TextFormField(
                      controller: _notasController,
                      decoration: const InputDecoration(
                        labelText: 'Notas',
                        hintText: 'Notas adicionais (opcional)',
                        prefixIcon: Icon(Icons.notes),
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 24),

                    // Informação
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '* Campos obrigatórios',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Botões de ação
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _carregando
                                ? null
                                : () => Navigator.of(context).pop(),
                            child: const Text('Cancelar'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: _carregando ? null : _salvar,
                            child: _carregando
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_isEdicao ? 'Atualizar' : 'Salvar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
