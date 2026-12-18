import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/constance.dart';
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
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 900; // ويندوز/لوحي

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _loginControllers.formKey,
          child: BlocListener<LoginScreenCubit, LoginScreenCubitState>(
            listenWhen: (prev, curr) => prev.loginStatus != curr.loginStatus,
            listener: _onLoginStateChanged,
            child: Row(
              children: [
                if (isWide)
                  Expanded(
                    flex: 6,
                    child: Stack(
                      children: [
                        Opacity(
                          opacity: 0.5,
                          child: Image.asset(
                            imagePathWallPaper,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(48),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Efficiently managing driver\'s licenses',
                                style: AppTextStyles.headlineLarge(
                                  context,
                                ).copyWith(fontSize: 34, height: 1.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'A unified system for issuing local and international licenses,\n '
                                'and for tracking tests and bookings in real time.',
                                style: AppTextStyles.titleMedium(
                                  context,
                                ).copyWith(fontSize: 18, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  flex: isWide ? 5 : 1,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'D',
                                      style: AppTextStyles.headlineMedium(
                                        context,
                                      ).copyWith(color: colorScheme.onSurface),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Driver\'s License System',
                                      style: AppTextStyles.titleMedium(
                                        context,
                                      ).copyWith(color: colorScheme.onSurface),
                                    ),
                                    Text(
                                      ' Go Digital Driving License',
                                      style: AppTextStyles.titleSmall(
                                        context,
                                      ).copyWith(color: colorScheme.onSurface),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Login To Your Account',
                              style: AppTextStyles.headlineLarge(
                                context,
                              ).copyWith(color: colorScheme.onSurface),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Enter your account details to continue',
                              style: AppTextStyles.titleMedium(
                                context,
                              ).copyWith(color: colorScheme.onSurface),
                            ),
                            const SizedBox(height: 24),
                            UserNameTextFormField(
                              loginControllers: _loginControllers,
                            ),
                            const SizedBox(height: 12),
                            PasswordTextFormField(
                              loginControllers: _loginControllers,
                            ),
                            const SizedBox(height: 10),
                            const IsRememberMeCheckboxWidget(),
                            const SizedBox(height: 20),
                            LoginButtonWidget(
                              loginControllers: _loginControllers,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;

//     return Scaffold(
//       body: SafeArea(
//         child: Form(
//           key: _loginControllers.formKey,
//           child: BlocListener<LoginScreenCubit, LoginScreenCubitState>(
//             listenWhen: (previous, current) =>
//                 previous.loginStatus != current.loginStatus,
//             listener: _onLoginStateChanged,
//             child: Stack(
//               children: [
//                 Container(
//                   width: double.infinity,
//                   height: double.infinity,
//                   decoration: BoxDecoration(
//                     color: colorScheme.surfaceContainerLow,
//                     border: Border(
//                       right: BorderSide(color: colorScheme.outlineVariant),
//                     ),
//                   ),
//                   child: Image.asset(
//                     imagePathWallPaper,
//                     fit: BoxFit.cover,
//                     width: double.infinity,
//                     height: double.infinity,
//                     //  color: colorScheme.onSurface.withOpacity(0.0),
//                   ),
//                 ),
//                 Center(
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 24,
//                       vertical: 20,
//                     ),
//                     child: ConstrainedBox(
//                       constraints: const BoxConstraints(maxWidth: 420),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             'Login To Your Account',
//                             textAlign: TextAlign.center,
//                             style: AppTextStyles.headlineLarge(
//                               context,
//                             ).copyWith(color: colorScheme.onSurface),
//                           ),
//                           verticalSpace(40),
//                           UserNameTextFormField(
//                             loginControllers: _loginControllers,
//                           ),
//                           verticalSpace(15),
//                           PasswordTextFormField(
//                             loginControllers: _loginControllers,
//                           ),
//                           verticalSpace(15),
//                           const IsRememberMeCheckboxWidget(),
//                           verticalSpace(15),
//                           LoginButtonWidget(
//                             loginControllers: _loginControllers,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
