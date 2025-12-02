import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/controllers/credencial_controller.dart';
import 'package:cofre_de_senhas/domain/entities/credencial.dart';

class TelaDetalhesCredencial extends StatefulWidget {
  final String credencialId;

  const TelaDetalhesCredencial({super.key, required this.credencialId});

  @override
  State<TelaDetalhesCredencial> createState() => _TelaDetalhesCredencialState();
}

class _TelaDetalhesCredencialState extends State<TelaDetalhesCredencial> {
  late final CredencialController _controller;
  bool _senhaVisivel = false;
  bool _carregando = true;
  Credencial? _credencial;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _controller = getIt<CredencialController>();
    _carregarCredencial();
  }

  Future<void> _carregarCredencial() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      await _controller.carregarCredenciais();

      final credencial = _controller.credenciais.firstWhere(
        (c) => c.id == widget.credencialId,
        orElse: () => throw Exception('Credencial não encontrada'),
      );

      setState(() {
        _credencial = credencial;
        _carregando = false;
      });
    } catch (e) {
      setState(() {
        _erro = e.toString();
        _carregando = false;
      });
    }
  }

  Future<void> _copiarParaClipboard(String texto, String campo) async {
    await Clipboard.setData(ClipboardData(text: texto));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$campo copiado!'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _editarCredencial() async {
    final resultado = await Navigator.pushNamed(
      context,
      '/formulario',
      arguments: widget.credencialId,
    );

    if (resultado == true) {
      // Recarrega os dados após edição
      _carregarCredencial();
    }
  }

  Future<void> _confirmarExclusao() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text(
          'Deseja realmente excluir a credencial "${_credencial?.nome}"?\n\nEsta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      try {
        await _controller.excluirCredencial(widget.credencialId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Credencial excluída com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
          // Volta para a tela principal
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao excluir: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_carregando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhes da Credencial')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_erro != null || _credencial == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhes da Credencial')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Erro ao carregar credencial',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _erro ?? 'Credencial não encontrada',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Voltar'),
              ),
            ],
          ),
        ),
      );
    }

    final credencial = _credencial!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Credencial'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editarCredencial,
            tooltip: 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmarExclusao,
            tooltip: 'Excluir',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card com ícone e nome
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        credencial.nome.isNotEmpty
                            ? credencial.nome[0].toUpperCase()
                            : '?',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            credencial.nome,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Criada em ${_formatarData(credencial.dataCriacao)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Login/Usuário
            _buildCampoDetalhes(
              context: context,
              icone: Icons.person,
              titulo: 'Login/Usuário',
              valor: credencial.login,
              onCopiar: () => _copiarParaClipboard(credencial.login, 'Login'),
            ),
            const SizedBox(height: 12),

            // Email
            _buildCampoDetalhes(
              context: context,
              icone: Icons.email,
              titulo: 'Email',
              valor: credencial.email,
              onCopiar: () => _copiarParaClipboard(credencial.email, 'Email'),
            ),
            const SizedBox(height: 12),

            // Senha
            _buildCampoSenha(context, credencial.senha),
            const SizedBox(height: 12),

            // Notas (se houver)
            if (credencial.temNotas) ...[
              _buildCampoDetalhes(
                context: context,
                icone: Icons.notes,
                titulo: 'Notas',
                valor: credencial.notas,
                maxLines: null,
              ),
              const SizedBox(height: 12),
            ],

            // Informações adicionais
            Card(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.5,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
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
                          'Informações',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      'Criada em',
                      _formatarDataCompleta(credencial.dataCriacao),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      context,
                      'Modificada em',
                      _formatarDataCompleta(credencial.dataModificacao),
                    ),
                    if (credencial.foiModificada) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        'Dias desde modificação',
                        '${credencial.diasDesdeModificacao} dia(s)',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampoDetalhes({
    required BuildContext context,
    required IconData icone,
    required String titulo,
    required String valor,
    VoidCallback? onCopiar,
    int? maxLines = 1,
  }) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    valor,
                    style: theme.textTheme.bodyLarge,
                    maxLines: maxLines,
                    overflow: maxLines != null ? TextOverflow.ellipsis : null,
                  ),
                ),
                if (onCopiar != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: onCopiar,
                    tooltip: 'Copiar',
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      foregroundColor: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampoSenha(BuildContext context, String senha) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Senha',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _senhaVisivel ? senha : '•' * senha.length,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontFamily: _senhaVisivel ? 'monospace' : null,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _senhaVisivel ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _senhaVisivel = !_senhaVisivel;
                    });
                  },
                  tooltip: _senhaVisivel ? 'Ocultar senha' : 'Mostrar senha',
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    foregroundColor: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () => _copiarParaClipboard(senha, 'Senha'),
                  tooltip: 'Copiar senha',
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    foregroundColor: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String valor) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          valor,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String _formatarDataCompleta(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year} às '
        '${data.hour.toString().padLeft(2, '0')}:'
        '${data.minute.toString().padLeft(2, '0')}';
  }
}
