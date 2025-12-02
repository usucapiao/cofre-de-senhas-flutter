import 'package:equatable/equatable.dart';  

/// Entidade SenhaMestra - Representa a senha mestra que protege o cofre

class SenhaMestra extends Equatable {
  /// Hash criptográfico da senha mestra
  /// Nunca armazenamos a senha em texto plano
  final String hashSenha;

  /// Data de criação da senha mestra
  final DateTime dataCriacao;

  /// Data da última modificação da senha
  final DateTime? dataUltimaModificacao;

  /// Número de tentativas de login com falha
  /// Útil para implementar bloqueio temporário
  final int tentativasFalhas;

  /// Data do último acesso bem-sucedido
  final DateTime? dataUltimoAcesso;

  const SenhaMestra({
    required this.hashSenha,
    required this.dataCriacao,
    this.dataUltimaModificacao,
    this.tentativasFalhas = 0,
    this.dataUltimoAcesso,
  });

  /// Factory constructor para criar uma nova senha mestra
  /// Recebe o hash já calculado (responsabilidade do serviço de criptografia)
  factory SenhaMestra.nova({required String hashSenha}) {
    final agora = DateTime.now();
    return SenhaMestra(
      hashSenha: hashSenha,
      dataCriacao: agora,
      dataUltimaModificacao: null,
      tentativasFalhas: 0,
      dataUltimoAcesso: null,
    );
  }

  /// Factory constructor para criar uma senha mestra vazia
  /// Usado apenas para testes ou inicialização
  factory SenhaMestra.vazia() {
    return SenhaMestra(hashSenha: '', dataCriacao: DateTime.now());
  }

  /// Cria uma cópia da senha mestra com campos atualizados
  SenhaMestra copyWith({
    String? hashSenha,
    DateTime? dataCriacao,
    DateTime? dataUltimaModificacao,
    int? tentativasFalhas,
    DateTime? dataUltimoAcesso,
  }) {
    return SenhaMestra(
      hashSenha: hashSenha ?? this.hashSenha,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataUltimaModificacao:
          dataUltimaModificacao ?? this.dataUltimaModificacao,
      tentativasFalhas: tentativasFalhas ?? this.tentativasFalhas,
      dataUltimoAcesso: dataUltimoAcesso ?? this.dataUltimoAcesso,
    );
  }

  /// Registra uma tentativa de login bem-sucedida
  /// Reseta o contador de tentativas falhas e atualiza último acesso
  SenhaMestra registrarAcessoSucesso() {
    return copyWith(tentativasFalhas: 0, dataUltimoAcesso: DateTime.now());
  }

  /// Registra uma tentativa de login com falha
  /// Incrementa o contador de tentativas falhas
  SenhaMestra registrarTentativaFalha() {
    return copyWith(tentativasFalhas: tentativasFalhas + 1);
  }

  /// Reseta o contador de tentativas falhas
  SenhaMestra resetarTentativasFalhas() {
    return copyWith(tentativasFalhas: 0);
  }

  /// Atualiza o hash da senha (quando usuário troca a senha)
  /// Atualiza a data de modificação automaticamente
  SenhaMestra atualizarHash(String novoHash) {
    return copyWith(
      hashSenha: novoHash,
      dataUltimaModificacao: DateTime.now(),
      tentativasFalhas: 0,
    );
  }

  /// Verifica se a senha mestra está válida (tem hash)
  bool get isValida => hashSenha.isNotEmpty;

  /// Verifica se há hash configurado
  bool get temHash => hashSenha.isNotEmpty;

  /// Verifica se a senha já foi modificada alguma vez
  bool get foiModificada => dataUltimaModificacao != null;

  /// Verifica se já houve algum acesso bem-sucedido
  bool get jaFoiAcessada => dataUltimoAcesso != null;

  /// Verifica se deve bloquear por excesso de tentativas
  /// Considera bloqueado após 5 tentativas falhas
  bool get devBloquear => tentativasFalhas >= 5;

  /// Verifica se há tentativas falhas registradas
  bool get temTentativasFalhas => tentativasFalhas > 0;

  /// Retorna a quantidade de dias desde a criação
  int get diasDesdeCriacao {
    return DateTime.now().difference(dataCriacao).inDays;
  }

  /// Retorna a quantidade de dias desde a última modificação
  /// Retorna null se nunca foi modificada
  int? get diasDesdeUltimaModificacao {
    if (dataUltimaModificacao == null) return null;
    return DateTime.now().difference(dataUltimaModificacao!).inDays;
  }

  /// Retorna a quantidade de dias desde o último acesso
  /// Retorna null se nunca foi acessada
  int? get diasDesdeUltimoAcesso {
    if (dataUltimoAcesso == null) return null;
    return DateTime.now().difference(dataUltimoAcesso!).inDays;
  }

  /// Verifica se a senha deve ser trocada por segurança
  /// Recomenda troca após 90 dias
  bool get deveSerTrocada {
    const diasMaximos = 90;

    if (dataUltimaModificacao != null) {
      return diasDesdeUltimaModificacao! >= diasMaximos;
    }

    return diasDesdeCriacao >= diasMaximos;
  }

  /// Retorna o número de tentativas restantes antes do bloqueio
  int get tentativasRestantes {
    const maxTentativas = 5;
    final restantes = maxTentativas - tentativasFalhas;
    return restantes > 0 ? restantes : 0;
  }

  /// Retorna mensagem de aviso baseada no número de tentativas
  String? get mensagemAviso {
    if (tentativasRestantes == 0) {
      return 'Conta bloqueada por excesso de tentativas. Aguarde ou redefina a senha.';
    } else if (tentativasRestantes <= 2) {
      return 'Atenção! Restam apenas $tentativasRestantes tentativa(s) antes do bloqueio.';
    }
    return null;
  }

  /// Calcula o nível de segurança baseado em tempo de uso
  /// Retorna: 'alta', 'média' ou 'baixa'
  String get nivelSeguranca {
    final dias = diasDesdeUltimaModificacao ?? diasDesdeCriacao;

    if (dias <= 30) return 'alta';
    if (dias <= 60) return 'média';
    return 'baixa';
  }

  /// Retorna uma representação segura da senha mestra
  /// Nunca expõe o hash completo
  String toStringSafe() {
    final hashParcial = hashSenha.length > 8
        ? '${hashSenha.substring(0, 4)}...${hashSenha.substring(hashSenha.length - 4)}'
        : '[HASH_CURTO]';

    return 'SenhaMestra(hash: $hashParcial, dataCriacao: $dataCriacao, '
        'tentativasFalhas: $tentativasFalhas)';
  }

  @override
  String toString() {
    return 'SenhaMestra(hashSenha: [PROTEGIDO], dataCriacao: $dataCriacao, '
        'dataUltimaModificacao: $dataUltimaModificacao, '
        'tentativasFalhas: $tentativasFalhas, '
        'dataUltimoAcesso: $dataUltimoAcesso)';
  }

  /// Lista de propriedades usadas para comparação
  /// Implementação do Equatable para comparar objetos por valor
  @override
  List<Object?> get props => [
    hashSenha,
    dataCriacao,
    dataUltimaModificacao,
    tentativasFalhas,
    dataUltimoAcesso,
  ];
}
