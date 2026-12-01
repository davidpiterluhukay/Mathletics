import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:mathletics/model/student_registration.dart';
import 'package:mathletics/view/login_screen.dart';
import 'package:mathletics/viewmodel/registration_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nisnController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  final _pinController = TextEditingController();
  final _viewModel = RegistrationViewModel();

  int? _grade;
  int? _schoolId;
  String? _gender;
  bool _hidePassword = true;
  bool _hideConfirmation = true;
  bool _hidePin = true;

  @override
  void initState() {
    super.initState();
    _viewModel.loadSchools();
  }

  @override
  void dispose() {
    _nisnController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _pinController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final registration = StudentRegistration(
      nisn: _nisnController.text.trim(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      grade: _grade!,
      gender: _gender!,
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      pin: _pinController.text,
      schoolId: _schoolId!,
    );

    final success = await _viewModel.register(registration);
    if (!mounted || !success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registrasi berhasil. Silakan login.')),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  InputDecoration _decoration(String label, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
    );
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    bool obscureText = false,
    Widget? suffixIcon,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLength: maxLength,
        obscureText: obscureText,
        textCapitalization: capitalization,
        decoration: _decoration(
          label,
          suffixIcon: suffixIcon,
        ).copyWith(counterText: ''),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RegistrationViewModel>.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1565C0), Color(0xFF90CAF9)],
              ),
            ),
            child: Consumer<RegistrationViewModel>(
              builder: (context, viewModel, _) => Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                  children: [
                    Container(
                      width: 270,
                      height: 90,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('images/logo2.png'),
                        ),
                      ),
                    ),
                    Text(
                      'Buat Akun Mathletics',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),

                    const SizedBox(height: 24),
                    _textField(
                      label: 'NISN',
                      controller: _nisnController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 20,
                      validator: (value) {
                        final required = _requiredText(value, 'NISN');
                        if (required != null) return required;
                        if (value!.trim().length < 4) {
                          return 'NISN terlalu pendek.';
                        }
                        return null;
                      },
                    ),
                    _textField(
                      label: 'Nama depan',
                      controller: _firstNameController,
                      capitalization: TextCapitalization.words,
                      maxLength: 20,
                      validator: (value) => _requiredText(value, 'Nama depan'),
                    ),
                    _textField(
                      label: 'Nama belakang',
                      controller: _lastNameController,
                      capitalization: TextCapitalization.words,
                      maxLength: 20,
                      validator: (value) =>
                          _requiredText(value, 'Nama belakang'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DropdownButtonFormField<int>(
                        initialValue: _grade,
                        decoration: _decoration('Kelas'),
                        items: const [10, 11, 12]
                            .map(
                              (grade) => DropdownMenuItem(
                                value: grade,
                                child: Text('Kelas $grade'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _grade = value),
                        validator: (value) =>
                            value == null ? 'Pilih kelas.' : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DropdownButtonFormField<String>(
                        initialValue: _gender,
                        decoration: _decoration('Jenis kelamin'),
                        items: const [
                          DropdownMenuItem(
                            value: 'Male',
                            child: Text('Laki-laki'),
                          ),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text('Perempuan'),
                          ),
                        ],
                        onChanged: (value) => setState(() => _gender = value),
                        validator: (value) =>
                            value == null ? 'Pilih jenis kelamin.' : null,
                      ),
                    ),
                    if (viewModel.schoolLoadError != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          viewModel.schoolLoadError!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: viewModel.isLoadingSchools
                              ? null
                              : _viewModel.loadSchools,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Muat ulang daftar sekolah'),
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(
                          viewModel.schools
                              .map((school) => school.id)
                              .join(','),
                        ),
                        initialValue: _schoolId,
                        decoration: _decoration('Sekolah').copyWith(
                          suffixIcon: viewModel.isLoadingSchools
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        items: viewModel.schools
                            .map(
                              (school) => DropdownMenuItem<int>(
                                value: school.id,
                                child: Text(school.name),
                              ),
                            )
                            .toList(),
                        onChanged:
                            viewModel.isLoadingSchools ||
                                viewModel.schools.isEmpty
                            ? null
                            : (value) => setState(() => _schoolId = value),
                        validator: (value) =>
                            value == null ? 'Pilih sekolah.' : null,
                      ),
                    ),
                    _textField(
                      label: 'Nomor telepon',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 20,
                      validator: (value) =>
                          _requiredText(value, 'Nomor telepon'),
                    ),
                    _textField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      maxLength: 40,
                      validator: (value) {
                        final required = _requiredText(value, 'Email');
                        if (required != null) return required;
                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value!.trim())) {
                          return 'Format email belum benar.';
                        }
                        return null;
                      },
                    ),
                    _textField(
                      label: 'Password (maksimal 15 karakter)',
                      controller: _passwordController,
                      obscureText: _hidePassword,
                      maxLength: 15,
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) {
                        final required = _requiredText(value, 'Password');
                        if (required != null) return required;
                        if (value!.length < 8) {
                          return 'Password minimal 8 karakter.';
                        }
                        return null;
                      },
                    ),
                    _textField(
                      label: 'Konfirmasi password',
                      controller: _confirmationController,
                      obscureText: _hideConfirmation,
                      maxLength: 15,
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _hideConfirmation = !_hideConfirmation,
                        ),
                        icon: Icon(
                          _hideConfirmation
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) {
                        final required = _requiredText(
                          value,
                          'Konfirmasi password',
                        );
                        if (required != null) return required;
                        if (value != _passwordController.text) {
                          return 'Konfirmasi password belum cocok.';
                        }
                        return null;
                      },
                    ),
                    _textField(
                      label: 'PIN siswa (6 digit)',
                      controller: _pinController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 6,
                      obscureText: _hidePin,
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _hidePin = !_hidePin),
                        icon: Icon(
                          _hidePin
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) {
                        final required = _requiredText(value, 'PIN');
                        if (required != null) return required;
                        if (value!.length != 6) {
                          return 'PIN harus terdiri dari 6 digit.';
                        }
                        return null;
                      },
                    ),
                    if (viewModel.errorMessage != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          viewModel.errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: viewModel.isSubmitting ? null : _submit,
                        child: viewModel.isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Daftar'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Akun siswa akan dimasukkan ke sekolah yang terdaftar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 12),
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
