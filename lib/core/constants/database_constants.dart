/// Constantes relacionadas ao banco de dados
class DatabaseConstants {
  // Prevenir instanciação
  DatabaseConstants._();

  /// Nome do banco de dados
  static const String databaseName = 'cofre_de_senhas.db';

  /// Versão do banco de dados
  static const int databaseVersion = 1;

  /// Nome da tabela de credenciais
  static const String tabelaCredenciais = 'credenciais';

  /// Nome da tabela de senha mestra
  static const String tabelaSenhaMestra = 'senha_mestra';

  // Colunas da tabela de credenciais
  static const String colCredencialId = 'id';
  static const String colCredencialNome = 'nome';
  static const String colCredencialLogin = 'login';
  static const String colCredencialSenha = 'senha';
  static const String colCredencialEmail = 'email';
  static const String colCredencialUrl = 'url';
  static const String colCredencialObservacoes = 'observacoes';
  static const String colCredencialCategoria = 'categoria';
  static const String colCredencialFavorita = 'favorita';
  static const String colCredencialIcone = 'icone';
  static const String colCredencialDataCriacao = 'data_criacao';
  static const String colCredencialDataModificacao = 'data_modificacao';

  // Colunas da tabela de senha mestra
  static const String colSenhaId = 'id';
  static const String colSenhaHash = 'hash_senha';
  static const String colSenhaDataCriacao = 'data_criacao';
  static const String colSenhaDataModificacao = 'data_modificacao';
  static const String colSenhaDataUltimoAcesso = 'data_ultimo_acesso';
  static const String colSenhaTentativasFalhas = 'tentativas_falhas';

  /// Script de criação da tabela de credenciais
  static const String createTableCredenciais = '''
    CREATE TABLE $tabelaCredenciais (
      $colCredencialId TEXT PRIMARY KEY,
      $colCredencialNome TEXT NOT NULL,
      $colCredencialLogin TEXT,
      $colCredencialSenha TEXT NOT NULL,
      $colCredencialEmail TEXT,
      $colCredencialUrl TEXT,
      $colCredencialObservacoes TEXT,
      $colCredencialCategoria TEXT,
      $colCredencialFavorita INTEGER NOT NULL DEFAULT 0,
      $colCredencialIcone TEXT,
      $colCredencialDataCriacao TEXT NOT NULL,
      $colCredencialDataModificacao TEXT NOT NULL
    )
  ''';

  /// Script de criação da tabela de senha mestra
  static const String createTableSenhaMestra = '''
    CREATE TABLE $tabelaSenhaMestra (
      $colSenhaId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colSenhaHash TEXT NOT NULL,
      $colSenhaDataCriacao TEXT NOT NULL,
      $colSenhaDataModificacao TEXT,
      $colSenhaDataUltimoAcesso TEXT,
      $colSenhaTentativasFalhas INTEGER NOT NULL DEFAULT 0
    )
  ''';

  /// Nome da tabela de chaves SSH
  static const String tabelaChavesSSH = 'chaves_ssh';

  // Colunas da tabela de chaves SSH
  static const String colChaveSSHId = 'id';
  static const String colChaveSSHNome = 'nome';
  static const String colChaveSSHPublica = 'chave_publica';
  static const String colChaveSSHPrivada = 'chave_privada';
  static const String colChaveSSHDescricao = 'descricao';
  static const String colChaveSSHDataCriacao = 'data_criacao';
  static const String colChaveSSHDataModificacao = 'data_modificacao';
}
