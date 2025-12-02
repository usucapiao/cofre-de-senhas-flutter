abstract class IDatabaseService {
  Future<void> inicializar();
  Future<void> fecharConexoes();
  Future<List<Map<String, dynamic>>> consultar(String query);
  Future<int> inserir(String tabela, Map<String, dynamic> dados);
  Future<int> atualizar(
    String tabela,
    Map<String, dynamic> dados,
    String where,
  );
  Future<int> excluir(String tabela, String where);
}
