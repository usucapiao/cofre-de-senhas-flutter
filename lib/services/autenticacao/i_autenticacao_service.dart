abstract class IAutenticacaoService {
  Future<bool> autenticar(String senha);
  void bloquear();
  bool estaAutenticado();
  void iniciarTimerBloqueio(int minutos);
  void resetarTimer();
}
