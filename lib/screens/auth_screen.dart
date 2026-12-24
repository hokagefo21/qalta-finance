import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/auth_form_cubit.dart';
import '../l10n/app_localizations.dart';
import '../repositories/auth_repository.dart';
import '../utils/app_config.dart';
import '../utils/app_error.dart';
import '../utils/validators.dart';

/// Вход и регистрация. Режим переключается кнопкой под формой.
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => AuthFormCubit(context.read<AuthRepository>()),
    child: const _AuthForm(),
  );
}

class _AuthForm extends StatefulWidget {
  const _AuthForm();

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthFormCubit>().submit(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: BlocBuilder<AuthFormCubit, AuthFormState>(
              builder: (context, state) => Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      appName,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.authHint, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l10n.email),
                      validator: (value) => Validators.email(value ?? '')
                          ? null
                          : l10n.invalidEmail,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(labelText: l10n.password),
                      validator: (value) => Validators.password(value ?? '')
                          ? null
                          : l10n.passwordShort,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    if (state.isRegistration) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.passwordRepeat,
                        ),
                        validator: (value) => value == _password.text
                            ? null
                            : l10n.passwordMismatch,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ],
                    if (state.error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        state.error!.text(l10n),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: state.isSubmitting ? null : _submit,
                      child: state.isSubmitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              state.isRegistration ? l10n.signUp : l10n.signIn,
                            ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: state.isSubmitting
                          ? null
                          : context.read<AuthFormCubit>().toggleMode,
                      child: Text(
                        state.isRegistration ? l10n.toSignIn : l10n.toSignUp,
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
