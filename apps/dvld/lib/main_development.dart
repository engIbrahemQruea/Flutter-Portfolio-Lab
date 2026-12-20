import 'package:dvld/core/config/app_bootstrap.dart';
import 'package:dvld/core/config/app_config.dart';
import 'package:dvld/core/helpers/constance.dart';

void main() async {
  final AppConfig appConfig = AppConfig(
    apiUrl: FlavorConstants.apiUrlDevelopment,
    appName: FlavorConstants.appNameDevelopment,
  );

  await bootstrapApp(appConfig: appConfig);
}
