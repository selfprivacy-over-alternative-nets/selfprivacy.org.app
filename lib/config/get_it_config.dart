import 'package:get_it/get_it.dart';
import 'package:selfprivacy/logic/get_it/api_config.dart';
import 'package:selfprivacy/logic/get_it/api_connection_repository.dart';
import 'package:selfprivacy/logic/get_it/console_model.dart';
import 'package:selfprivacy/logic/get_it/navigation.dart';
import 'package:selfprivacy/logic/get_it/resources_model.dart';

export 'package:selfprivacy/logic/get_it/api_config.dart';
export 'package:selfprivacy/logic/get_it/api_connection_repository.dart';
export 'package:selfprivacy/logic/get_it/console_model.dart';
export 'package:selfprivacy/logic/get_it/navigation.dart';

final GetIt getIt = GetIt.instance;

Future<void> getItSetup() async {
  getIt
    ..registerSingleton<NavigationService>(NavigationService())
    ..registerSingleton<ConsoleModel>(ConsoleModel())
    ..registerSingleton<ResourcesModel>(ResourcesModel()..init())
    ..registerSingleton<WizardDataModel>(WizardDataModel()..init());

  // The connection is registered here but NOT started: its first request (ApiConnectionRepository.init) goes to
  // the configured server, and main() may still replace the server saved from an earlier run (a debug build
  // made for another server). main() starts it once the server is settled.
  final apiConfigModel = ApiConfigModel();
  getIt
    ..registerSingleton<ApiConfigModel>(apiConfigModel)
    ..registerSingleton<ApiConnectionRepository>(ApiConnectionRepository());

  await getIt.allReady();
}
