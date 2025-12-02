import 'package:flutter/material.dart';

/// Widget reutilizável para exibir indicadores de carregamento
/// Segue os princípios de Single Responsibility e Open/Closed do SOLID
class LoadingWidget extends StatelessWidget {
  /// Mensagem opcional a ser exibida abaixo do indicador
  final String? mensagem;

  /// Cor do indicador de carregamento
  final Color? cor;

  /// Tamanho do indicador (padrão: 40.0)
  final double tamanho;

  /// Se true, exibe um overlay semitransparente sobre a tela
  final bool comOverlay;

  /// Cor de fundo do overlay
  final Color corOverlay;

  const LoadingWidget({
    super.key,
    this.mensagem,
    this.cor,
    this.tamanho = 40.0,
    this.comOverlay = false,
    this.corOverlay = Colors.black54,
  });

  @override
  Widget build(BuildContext context) {
    final Widget conteudo = _buildConteudo(context);

    if (comOverlay) {
      return _buildComOverlay(conteudo);
    }

    return conteudo;
  }

  /// Constrói o conteúdo principal do loading
  Widget _buildConteudo(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: tamanho,
            height: tamanho,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                cor ?? Theme.of(context).primaryColor,
              ),
              strokeWidth: 3.0,
            ),
          ),
          if (mensagem != null && mensagem!.isNotEmpty) ...[
            const SizedBox(height: 16.0),
            Text(
              mensagem!,
              style: TextStyle(
                fontSize: 14.0,
                color: cor ?? Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  /// Constrói o widget com overlay semitransparente
  Widget _buildComOverlay(Widget conteudo) {
    return Stack(
      children: [
        ModalBarrier(dismissible: false, color: corOverlay),
        conteudo,
      ],
    );
  }
}

/// Widget de loading para ser usado em botões
class LoadingButton extends StatelessWidget {
  final Color? cor;
  final double tamanho;

  const LoadingButton({
    super.key,
    this.cor = Colors.white,
    this.tamanho = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(cor ?? Colors.white),
        strokeWidth: 2.0,
      ),
    );
  }
}

/// Widget de loading linear (barra de progresso)
class LoadingLinear extends StatelessWidget {
  final Color? cor;
  final Color? corFundo;
  final double? valor;
  final double altura;

  const LoadingLinear({
    super.key,
    this.cor,
    this.corFundo,
    this.valor,
    this.altura = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: altura,
      child: LinearProgressIndicator(
        value: valor,
        backgroundColor: corFundo ?? Colors.grey[200],
        valueColor: AlwaysStoppedAnimation<Color>(
          cor ?? Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}

/// Widget de loading com shimmer effect (para listas)
class LoadingShimmer extends StatefulWidget {
  final double largura;
  final double altura;
  final BorderRadius? borderRadius;

  const LoadingShimmer({
    super.key,
    required this.largura,
    required this.altura,
    this.borderRadius,
  });

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _animation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.largura,
          height: widget.altura,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(4.0),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                Color(0xFFE0E0E0),
                Color(0xFFF5F5F5),
                Color(0xFFE0E0E0),
              ],
              stops: [
                _animation.value - 1,
                _animation.value,
                _animation.value + 1,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Widget de loading para cards de credenciais
class LoadingCredencialCard extends StatelessWidget {
  const LoadingCredencialCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LoadingShimmer(
              largura: double.infinity,
              altura: 20.0,
              borderRadius: BorderRadius.circular(4.0),
            ),
            const SizedBox(height: 12.0),
            LoadingShimmer(
              largura: 200.0,
              altura: 16.0,
              borderRadius: BorderRadius.circular(4.0),
            ),
            const SizedBox(height: 8.0),
            LoadingShimmer(
              largura: 150.0,
              altura: 16.0,
              borderRadius: BorderRadius.circular(4.0),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget de loading para lista de credenciais
class LoadingCredenciaisList extends StatelessWidget {
  final int quantidade;

  const LoadingCredenciaisList({super.key, this.quantidade = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: quantidade,
      itemBuilder: (context, index) {
        return const LoadingCredencialCard();
      },
    );
  }
}
