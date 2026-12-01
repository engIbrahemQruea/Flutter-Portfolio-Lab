import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/login/presentation/logic/login_screen_cubit/login_screen_cubit.dart';
import 'package:dvld/features/login/presentation/screens/widgets/login_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginScreenControllers _loginControllers;

  @override
  void initState() {
    super.initState();
    _loginControllers = LoginScreenControllers();
    context.read<LoginScreenCubit>().loadSavedCredentials();
  }

  @override
  void dispose() {
    _loginControllers.dispose();
    super.dispose();
  }

  void _onLoginStateChanged(BuildContext context, LoginScreenCubitState state) {
    final status = state.loginStatus;

    if (status.isLoading) {
      AppDialogs.showLoading(context: context, message: 'Please wait...');
      return;
    }

    if (status.isSuccess) {
      AppDialogs.dismiss(context);
      context.goNamed(DRoutes.dashboard);
      return;
    }

    if (status.isFailure) {
      AppDialogs.dismiss(context);
      AppDialogs.showFailure(
        context: context,
        title: 'Login Failed',
        buttonText: 'Ok',
        message: state.errorMessage ?? 'Something went wrong',
      );
      return;
    }

    if (status.isInactiveAccount) {
      AppDialogs.dismiss(context);
      AppDialogs.showWarning(
        context: context,
        title: 'Inactive Account',
        buttonText: 'Ok',
        message: state.errorMessage ?? 'User is not active',
      );
      return;
    }

    if (status.isLoadedCredentials) {
      _loginControllers.initControllers(state.userEntity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _loginControllers.formKey,
          child: BlocListener<LoginScreenCubit, LoginScreenCubitState>(
            listenWhen: (previous, current) =>
                previous.loginStatus != current.loginStatus,
            listener: _onLoginStateChanged,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Login To Your Account',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.headlineLarge(
                          context,
                        ).copyWith(color: colorScheme.onSurface),
                      ),
                      verticalSpace(40),
                      UserNameTextFormField(
                        loginControllers: _loginControllers,
                      ),
                      verticalSpace(15),
                      PasswordTextFormField(
                        loginControllers: _loginControllers,
                      ),
                      verticalSpace(15),
                      const IsRememberMeCheckboxWidget(),
                      verticalSpace(15),
                      LoginButtonWidget(loginControllers: _loginControllers),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
