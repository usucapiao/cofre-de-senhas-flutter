// Stub para plataformas não-web
// Esse arquivo é usado quando dart:html não está disponível
library;

void saveFile(String content, String filename) {
  throw UnsupportedError(
    'Salvamento de arquivo não suportado nesta plataforma',
  );
}

Future<String?> pickFile() async {
  throw UnsupportedError('Seleção de arquivo não suportada nesta plataforma');
}
