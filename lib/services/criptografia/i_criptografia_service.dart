abstract class ICriptografiaService {
  String criptografar(String texto);
  String descriptografar(String textoCriptografado);
  String gerarHash(String texto);
  bool verificarHash(String texto, String hash);
}
