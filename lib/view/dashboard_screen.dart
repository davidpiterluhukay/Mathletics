import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mathletics/view/login_screen.dart';
import 'package:mathletics/viewmodel/dashboard_view_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DashboardViewModel()..loadSession();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final success = await _viewModel.logout();
    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage ?? 'Sesi belum dapat dihapus.'),
        ),
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const gradient = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1565C0), Color(0xFF90CAF9)],
      ),
    );

    return ChangeNotifierProvider<DashboardViewModel>.value(
      value: _viewModel,
      child: Consumer<DashboardViewModel>(
        builder: (context, viewModel, _) => Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('Dashboard Siswa'),
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            flexibleSpace: const DecoratedBox(decoration: gradient),
            actions: [
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: viewModel.isLoggingOut ? null : _logout,
                icon: viewModel.isLoggingOut
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Container(
            decoration: gradient,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang di Mathletics!',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Siap berlatih matematika hari ini?',
                      style: TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: const Text('Akun siswa'),
                        subtitle: Text(
                          viewModel.studentEmail ??
                              'Email sesi tidak ditemukan',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
