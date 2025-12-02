import 'package:flutter/material.dart';

class BotaoPrimarioWidget extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool carregando;
  final IconData? icone;
  final Color? cor;

  const BotaoPrimarioWidget({
    super.key,
    required this.texto,
    this.onPressed,
    this.carregando = false,
    this.icone,
    this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: carregando ? null : onPressed,
        style: cor != null
            ? ElevatedButton.styleFrom(backgroundColor: cor)
            : null,
        child: carregando
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icone != null) ...[Icon(icone), const SizedBox(width: 8)],
                  Text(texto),
                ],
              ),
      ),
    );
  }
}
