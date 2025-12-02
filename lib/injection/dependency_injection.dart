import 'package:get_it/get_it.dart';

import 'package:cofre_de_senhas/services/database/i_database_service.dart';
import 'package:cofre_de_senhas/services/database/database_service_impl.dart';
import 'package:cofre_de_senhas/services/criptografia/i_criptografia_service.dart';
import 'package:cofre_de_senhas/services/criptografia/criptografia_service_impl.dart';
import 'package:cofre_de_senhas/services/autenticacao/i_autenticacao_service.dart';
import 'package:cofre_de_senhas/services/autenticacao/autenticacao_service_impl.dart';

import 'package:cofre_de_senhas/domain/repositories/i_credencial_repository.dart';
import 'package:cofre_de_senhas/domain/repositories/i_senha_mestra_repository.dart';
import 'package:cofre_de_senhas/data/repositories/credencial_repository_impl.dart';
import 'package:cofre_de_senhas/data/repositories/senha_mestra_repository_impl.dart';

import 'package:cofre_de_senhas/domain/usecases/credencial/adicionar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/atualizar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/excluir_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/buscar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/buscar_credencial_por_id_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/pesquisar_credencial_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/exportar_credenciais_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/credencial/importar_credenciais_usecase.dart';

import 'package:cofre_de_senhas/domain/usecases/autenticacao/autenticar_usuario_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/criar_senha_mestra_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/alterar_senha_mestra_usecase.dart';
import 'package:cofre_de_senhas/domain/usecases/autenticacao/redefinir_senha_mestra_usecase.dart';

import 'package:cofre_de_senhas/presentation/controllers/login_controller.dart';
import 'package:cofre_de_senhas/presentation/controllers/credencial_controller.dart';

final getIt = GetIt.instance;

Future<void> configurarDependencias() async {
  getIt.registerLazySingleton<IDatabaseService>(() => DatabaseServiceImpl());

  getIt.registerFactory<ICriptografiaService>(
    () => CriptografiaServiceImpl(chave: ''),
  );

  getIt.registerLazySingleton<IAutenticacaoService>(
    () => AutenticacaoServiceImpl(
      senhaRepository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton<ISenhaMestraRepository>(
    () => SenhaMestraRepositoryImpl(databaseService: getIt<IDatabaseService>()),
  );

  getIt.registerLazySingleton<ICredencialRepository>(
    () => CredencialRepositoryImpl(
      databaseService: getIt<IDatabaseService>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => AdicionarCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => AtualizarCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => ExcluirCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => BuscarCredenciaisUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => BuscarCredencialPorIdUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => PesquisarCredencialUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => ExportarCredenciaisUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => ImportarCredenciaisUseCase(getIt<ICredencialRepository>()),
  );

  getIt.registerLazySingleton(
    () => AutenticarUsuarioUseCase(
      repository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => CriarSenhaMestraUseCase(
      repository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => AlterarSenhaMestraUseCase(
      repository: getIt<ISenhaMestraRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => RedefinirSenhaMestraUseCase(
      senhaMestraRepository: getIt<ISenhaMestraRepository>(),
      credencialRepository: getIt<ICredencialRepository>(),
      criptografiaService: getIt<ICriptografiaService>(),
    ),
  );

  getIt.registerFactory(
    () => LoginController(
      autenticarUseCase: getIt<AutenticarUsuarioUseCase>(),
      criarSenhaMestraUseCase: getIt<CriarSenhaMestraUseCase>(),
      senhaRepository: getIt<ISenhaMestraRepository>(),
      autenticacaoService: getIt<IAutenticacaoService>(),
    ),
  );

  getIt.registerFactory(
    () => CredencialController(
      adicionarUseCase: getIt<AdicionarCredencialUseCase>(),
      atualizarUseCase: getIt<AtualizarCredencialUseCase>(),
      excluirUseCase: getIt<ExcluirCredencialUseCase>(),
      buscarUseCase: getIt<BuscarCredenciaisUseCase>(),
      buscarPorIdUseCase: getIt<BuscarCredencialPorIdUseCase>(),
      pesquisarUseCase: getIt<PesquisarCredencialUseCase>(),
      exportarUseCase: getIt<ExportarCredenciaisUseCase>(),
      importarUseCase: getIt<ImportarCredenciaisUseCase>(),
    ),
  );
}

Future<void> limparDependencias() async {
  await getIt.reset();
}

void configurarCriptografia(String senhaMestra) {
  if (getIt.isRegistered<ICriptografiaService>()) {
    getIt.unregister<ICriptografiaService>();
  }
  getIt.registerFactory<ICriptografiaService>(
    () => CriptografiaServiceImpl(chave: senhaMestra),
  );
}
