import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'utils/app_theme.dart';
import 'services/auth_service.dart';
import 'models/usuario.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/residente_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('es', null);
  runApp(const CondoGateApp());
}

class CondoGateApp extends StatelessWidget {
  const CondoGateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CondoGate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const _SplashRouter(),
    );
  }
}

class _SplashRouter extends StatefulWidget {
  const _SplashRouter();

  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  @override
  void initState() {
    super.initState();
    _redirigir();
  }

  Future<void> _redirigir() async {
    final auth = AuthService();
    final usuario = await auth.getUsuarioActual();
    if (!mounted) return;
    if (usuario == null) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else if (usuario.rol == Rol.residente) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => ResidenteHomeScreen(usuario: usuario)));
    } else {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => HomeScreen(usuario: usuario)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment, size: 48, color: AppTheme.primary),
            SizedBox(height: 16),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
