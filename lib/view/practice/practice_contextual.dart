import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mathletics/model/practice_contextual_question.dart';
import 'package:mathletics/viewmodel/practice_contextual_view_model.dart';

class PracticeContextual extends StatefulWidget {
  const PracticeContextual({super.key});

  @override
  State<PracticeContextual> createState() => _PracticeContextualState();
}

class _PracticeContextualState extends State<PracticeContextual> {
  late final PracticeContextualViewModel _viewModel;
  final TextEditingController _answerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = PracticeContextualViewModel()..load();
  }

  @override
  void dispose() {
    _answerController.dispose();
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

    return ChangeNotifierProvider<PracticeContextualViewModel>.value(
      value: _viewModel,
      child: Consumer<PracticeContextualViewModel>(
        builder: (context, viewModel, _) => Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            toolbarHeight: 72,
            backgroundColor: const Color(0xFF0D47A1),
            foregroundColor: Colors.white,
            title: const Text(
              'Latihan Soal Matematika Kontekstual',
              maxLines: 2,
              style: TextStyle(fontSize: 16),
            ),
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(gradient: gradient),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildProfileCard(viewModel),
                    const SizedBox(height: 16),
                    _buildQuestionCard(viewModel),
                    const SizedBox(height: 16),
                    _buildAnswerCard(viewModel),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(PracticeContextualViewModel viewModel) {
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
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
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
            Text(profile.schoolName),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(PracticeContextualViewModel viewModel) {
    if (viewModel.isLoadingQuestion) {
      return const Card(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (viewModel.questionErrorMessage != null) {
      return Card(
        color: Colors.white,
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
                onPressed: viewModel.loadQuestion,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final question = viewModel.question;
    if (question == null) {
      return const Card(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Soal belum tersedia.'),
        ),
      );
    }

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _buildNarration(question),
      ),
    );
  }

  Widget _buildNarration(PracticeContextualQuestion question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Soal',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          question.narration,
          textAlign: TextAlign.justify,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildAnswerCard(PracticeContextualViewModel viewModel) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Jawaban',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _answerController,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]')),
              ],
              decoration: const InputDecoration(
                hintText: 'Masukkan jawaban angka',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed:
                  viewModel.question == null || viewModel.isLoadingQuestion
                  ? null
                  : () => _checkAnswer(viewModel),
              child: const Text('Cek Jawaban'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: viewModel.isLoadingQuestion
                  ? null
                  : () {
                      _answerController.clear();
                      viewModel.loadQuestion();
                    },
              icon: const Icon(Icons.refresh),
              label: const Text('Ganti Soal'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkAnswer(PracticeContextualViewModel viewModel) async {
    if (_answerController.text.trim().isEmpty ||
        num.tryParse(_answerController.text.trim()) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan jawaban berupa angka.')),
      );
      return;
    }

    final isCorrect = viewModel.checkAnswer(_answerController.text);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? Colors.green : Colors.red,
              size: 64,
            ),
            const SizedBox(height: 12),
            Text(
              isCorrect ? 'Benar' : 'Salah',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
