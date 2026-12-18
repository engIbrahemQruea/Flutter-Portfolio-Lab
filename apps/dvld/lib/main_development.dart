import 'package:dvld/core/config/app_bootstrap.dart';
import 'package:dvld/core/config/app_config.dart';
import 'package:dvld/core/helpers/constance.dart';

void main() async {
  final AppConfig appConfig = AppConfig(
    apiUrl: FlavorConstants.apiUrlStaging,
    appName: FlavorConstants.appNameStaging,
  );

  await bootstrapApp(appConfig: appConfig);
}
