import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mathletics/view/dashboard_screen.dart';
import 'package:mathletics/view/login_screen.dart';
import 'package:mathletics/viewmodel/splash_view_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final SplashViewModel _viewModel;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _viewModel = SplashViewModel()..addListener(_handleViewModelChange);
    _viewModel.startSplash();
  }

  void _handleViewModelChange() {
    if (!_viewModel.shouldNavigate || _hasNavigated || !mounted) return;
    _hasNavigated = true;

    final nextScreen = _viewModel.hasActiveSession
        ? const DashboardScreen()
        : const LoginScreen();

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => nextScreen));
  }

  @override
  void dispose() {
    _viewModel.removeListener(_handleViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SplashViewModel>.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FF),
        body: SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue, Color.fromARGB(255, 3, 80, 116)],
              ),
            ),
            child: Consumer<SplashViewModel>(
              builder: (context, viewModel, _) {
                final profile = viewModel.profile;
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('images/logo.png', width: 170, height: 170),
                        const SizedBox(height: 24),
                        if (viewModel.isLoading && profile == null) ...[
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          const Text('Memuat profil aplikasi...'),
                        ] else if (viewModel.errorMessage != null &&
                            profile == null) ...[
                          const Icon(Icons.wifi_off_rounded, size: 38),
                          const SizedBox(height: 12),
                          const Text(
                            'Profil aplikasi tidak dapat dimuat.',
                            textAlign: TextAlign.center,
                          ),
                        ] else if (profile != null) ...[
                          Text(
                            profile.appName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            profile.appDescription,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            profile.appSlogan,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
