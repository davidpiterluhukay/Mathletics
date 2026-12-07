import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mathletics/model/dashboard_menu.dart';
import 'package:mathletics/view/assesment/assesment_dashboard.dart';
import 'package:mathletics/view/history/history_dashboard.dart';
import 'package:mathletics/view/login_screen.dart';
import 'package:mathletics/view/practice/practice_dashboard.dart';
import 'package:mathletics/view/profile/profile_dashboard.dart';
import 'package:mathletics/view/schedule/schedule_dashboard.dart';
import 'package:mathletics/view/topup/topup_dashboard.dart';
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
    _viewModel = DashboardViewModel()..loadProfile();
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
          content: Text(
            _viewModel.logoutErrorMessage ?? 'Sesi belum dapat dihapus.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  IconData _genderIcon(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.person_outline;
    }
  }

  String _genderLabel(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return 'Laki-laki';
      case 'female':
        return 'Perempuan';
      default:
        return gender.isEmpty ? 'Jenis kelamin tidak tersedia' : gender;
    }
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
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth <= 400
        ? 2
        : screenWidth <= 550
        ? 3
        : 4;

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
              child: SingleChildScrollView(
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
                    _buildStudentProfileCard(viewModel),
                    const SizedBox(height: 24),
                    Text(
                      'Menu Utama',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      itemCount: viewModel.menuItems.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: screenWidth <= 400 ? 0.95 : 0.9,
                      ),
                      itemBuilder: (context, index) {
                        final menu = viewModel.menuItems[index];
                        final isSelected =
                            viewModel.selectedMenuTitle == menu.title;
                        return _buildMenuCard(
                          menu: menu,
                          isSelected: isSelected,
                          onTap: () {
                            viewModel.selectMenu(menu);
                            _openMenuDashboard(menu);
                          },
                        );
                      },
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

  void _openMenuDashboard(DashboardMenu menu) {
    final Widget destination;
    switch (menu.routeKey) {
      case 'practice':
        destination = const PracticeDashboard();
        break;
      case 'assesment':
        destination = const AssesmentDashboard();
        break;
      case 'history':
        destination = const HistoryDashboard();
        break;
      case 'schedule':
        destination = const ScheduleDashboard();
        break;
      case 'profile':
        destination = const ProfileDashboard();
        break;
      case 'topup':
        destination = const TopupDashboard();
        break;
      default:
        return;
    }

    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => destination));
  }

  Widget _buildStudentProfileCard(DashboardViewModel viewModel) {
    if (viewModel.isLoadingProfile) {
      return const Card(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final profile = viewModel.studentProfile;
    if (profile == null) {
      return Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                viewModel.profileErrorMessage ?? 'Profil siswa tidak tersedia.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: viewModel.loadProfile,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      color: Colors.white,
      child: ListTile(
        isThreeLine: true,
        leading: CircleAvatar(child: Icon(_genderIcon(profile.gender))),
        title: Text(profile.fullName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              profile.email.isNotEmpty
                  ? profile.email
                  : (viewModel.studentEmail ?? 'Email tidak tersedia'),
            ),
            Text(_genderLabel(profile.gender)),
            Text(profile.schoolName),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required DashboardMenu menu,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: isSelected ? 6 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? const Color(0xFF123B70) : Colors.transparent,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Image.asset(menu.assetPath, fit: BoxFit.contain)),
              const SizedBox(height: 8),
              Text(
                menu.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF203D78),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
