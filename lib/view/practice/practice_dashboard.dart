import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mathletics/model/practice_question_model.dart';
import 'package:mathletics/viewmodel/practice_dashboard_view_model.dart';

class PracticeDashboard extends StatefulWidget {
  const PracticeDashboard({super.key});

  @override
  State<PracticeDashboard> createState() => _PracticeDashboardState();
}

class _PracticeDashboardState extends State<PracticeDashboard> {
  late final PracticeDashboardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PracticeDashboardViewModel()..loadDashboard();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1565C0), Color(0xFF90CAF9)],
    );
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth < 400
        ? 3
        : ((screenWidth / 150).floor().clamp(3, 5)).toInt();

    return ChangeNotifierProvider<PracticeDashboardViewModel>.value(
      value: _viewModel,
      child: Consumer<PracticeDashboardViewModel>(
        builder: (context, viewModel, _) => Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: const Color(0xFF0D47A1),
            foregroundColor: Colors.white,
            title: Row(
              children: [
                Image.asset(
                  'images/logo.png',
                  width: 42,
                  height: 42,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Menu Latihan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          body: Container(
            decoration: const BoxDecoration(gradient: gradient),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStudentProfileCard(viewModel),
                    const SizedBox(height: 24),
                    Text(
                      'Materi Latihan',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildQuestionGrid(viewModel, crossAxisCount),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentProfileCard(PracticeDashboardViewModel viewModel) {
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
                onPressed: viewModel.loadStudentProfile,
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

  Widget _buildQuestionGrid(
    PracticeDashboardViewModel viewModel,
    int crossAxisCount,
  ) {
    if (viewModel.isLoadingQuestions) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (viewModel.questionErrorMessage != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                viewModel.questionErrorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: viewModel.loadQuestionModels,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.questionModels.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text('Belum ada materi latihan.')),
        ),
      );
    }

    return GridView.builder(
      itemCount: viewModel.questionModels.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) =>
          _buildQuestionCard(viewModel.questionModels[index]),
    );
  }

  Widget _buildQuestionCard(PracticeQuestionModel question) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  question.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF203D78),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const Divider(),
            Text(
              question.readableDescription,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade700),
            ),
          ],
        ),
      ),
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
}
