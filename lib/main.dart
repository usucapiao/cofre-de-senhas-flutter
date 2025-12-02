import 'package:flutter/material.dart';
import 'package:cofre_de_senhas/injection/dependency_injection.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_login.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_principal.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_detalhes_credencial.dart';
import 'package:cofre_de_senhas/presentation/screens/tela_formulario_credencial.dart';
import 'package:cofre_de_senhas/services/database/i_database_service.dart';

void main() async {
  // Garante que os bindings do Flutter estão inicializados
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Configura todas as dependências da aplicação
    debugPrint('[MAIN] Configurando dependências...');
    await configurarDependencias();
    debugPrint('[MAIN] Dependências configuradas com sucesso!');

    // NÃO inicializa o banco aqui - será lazy loaded quando necessário

    runApp(const CofreDeSenhasApp());
  } catch (e, stackTrace) {
    debugPrint('Erro na inicialização: $e');
    debugPrint('Stack trace: $stackTrace');

    // Exibe erro na tela
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Erro ao inicializar o aplicativo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    e.toString(),
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CofreDeSenhasApp extends StatelessWidget {
  const CofreDeSenhasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cofre de Senhas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,

      // Rotas nomeadas
      initialRoute: '/login', // Vai direto para login, sem splash
      routes: {
        '/': (context) => const TelaLogin(), // Rota raiz também é login
        '/login': (context) => const TelaLogin(),
        '/principal': (context) => const TelaPrincipal(),
        '/formulario': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return TelaFormularioCredencial(
            credencialId: args is String ? args : null,
          );
        },
      },
      // Rota dinâmica para passar o ID da credencial
      onGenerateRoute: (settings) {
        if (settings.name == '/detalhes') {
          final credencialId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) =>
                TelaDetalhesCredencial(credencialId: credencialId),
            settings: settings,
          );
        }
        return null;
      },
    );
  }
}

/// Tela de splash inicial
///
/// Verifica se já existe senha mestra configurada e
/// navega para a tela apropriada
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _verificarSenhaMestra();
  }

  Future<void> _verificarSenhaMestra() async {
    try {
      debugPrint('[SPLASH] Iniciando verificação...');

      if (!mounted) return;

      // Tenta inicializar o banco com timeout
      debugPrint('[SPLASH] Tentando inicializar banco de dados...');
      try {
        await getIt<IDatabaseService>().inicializar().timeout(
          const Duration(seconds: 5),
        );
        debugPrint('[SPLASH] Banco inicializado com sucesso!');
      } catch (dbError) {
        debugPrint('[SPLASH] Erro ao inicializar banco: $dbError');
        // Continua mesmo com erro do banco
      }

      if (!mounted) return;

      // Aguarda um pouco para transição suave
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      debugPrint('[SPLASH] Navegando para tela de login...');
      Navigator.of(context).pushReplacementNamed('/login');
    } catch (e, stackTrace) {
      debugPrint('[SPLASH] Erro geral: $e');
      debugPrint('[SPLASH] Stack trace: $stackTrace');

      if (!mounted) return;

      // Tenta navegar mesmo com erro
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock,
              size: 100,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            const SizedBox(height: 24),
            Text(
              'Cofre de Senhas',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Suas senhas seguras',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 48),
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tela de configurações
class TelaConfiguracoes extends StatelessWidget {
  const TelaConfiguracoes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ajustes Gerais',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Outras configurações...
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              '⚠️ Importante: No navegador, faça backup regular!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Os dados podem ser perdidos se limpar o cache do navegador.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Lembrete de Backup',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '⚙️ Configure o lembrete para fazer backup dos seus dados.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Ação para configurar lembrete
              },
              child: const Text('Configurar Lembrete'),
            ),
          ],
        ),
      ),
    );
  }
}

// Timer para lembrar usuário de fazer backup a cada X dias
