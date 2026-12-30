import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api/api_exception.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../validators.dart';

class LoginScreen extends StatefulWidget {
  final String subtitle;
  final Widget? footer;

  const LoginScreen({super.key, required this.subtitle, this.footer});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = context.read<AuthProvider>().sessionMessage;
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().login(_username.text.trim(), _password.text);
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.navy,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              color: AppColors.cream,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(key: _formKey, child: _buildFields()),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildFields() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.menu_book_rounded, size: 48, color: AppColors.gold),
      const SizedBox(height: 12),
      Text('Book & Borrow', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
      Text(
        widget.subtitle,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 24),
      TextFormField(
        controller: _username,
        autofocus: true,
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(labelText: 'Korisničko ime'),
        validator: Validators.required('Korisničko ime je obavezno.'),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _password,
        obscureText: !_isPasswordVisible,
        decoration: InputDecoration(
          labelText: 'Lozinka',
          suffixIcon: IconButton(
            tooltip: _isPasswordVisible ? 'Sakrij lozinku' : 'Prikaži lozinku',
            icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
          ),
        ),
        validator: Validators.required('Lozinka je obavezna.'),
        onFieldSubmitted: (String value) => _submit(),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
        ),
      ],
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _isLoading ? null : _submit,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(_isLoading ? 'Prijava u toku...' : 'Prijavi se'),
        ),
      ),
      if (widget.footer != null) ...[const SizedBox(height: 12), widget.footer!],
    ],
  );
}
