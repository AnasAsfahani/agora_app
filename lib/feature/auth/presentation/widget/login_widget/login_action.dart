import 'package:agora_app/core/routes/routes.dart';
import 'package:agora_app/feature/home/presentation/pages/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/errors/auth_error/auth_error.dart';
import '../../../data/models/login/login_request_model.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';
import '../shared/auth_primary_button.dart';

class LoginAction extends StatelessWidget {
  const LoginAction({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    super.key,
  });
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listenWhen: (_, state) => state.maybeWhen(
      authenticated: () => true,
      error: (_) => true,
      orElse: () => false,
    ),
    listener: (context, state) => state.maybeWhen(
      authenticated: () => {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return HomeScreen();
            },
          ),
        ),
      },
      error: (message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(errorMessage(message))));
        return null;
      },
      orElse: () {
        return null;
      },
    ),
    buildWhen: (previous, current) =>
        previous.maybeWhen(loading: () => true, orElse: () => false) ||
        current.maybeWhen(loading: () => true, orElse: () => false),
    builder: (context, state) {
      final loading = state.maybeWhen(loading: () => true, orElse: () => false);
      return AuthPrimaryButton(
        label: 'Sign in',
        isLoading: loading,
        onPressed: loading
            ? null
            : () {
                if (formKey.currentState?.validate() ?? false) {
                  context.read<AuthCubit>().login(
                    LoginRequestModel(
                      email: emailController.text.trim(),
                      password: passwordController.text,
                    ),
                  );
                }
              },
      );
    },
  );
}
