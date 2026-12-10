// Adapted from dartvcr (GPL-3.0); see NOTICE.

/// sp_vcr records HTTP interactions to cassettes on disk and replays them
/// deterministically, so a test suite never has to reach the network.
library;

export 'src/advanced_options.dart';
export 'src/cassette.dart';
export 'src/censor_element.dart';
export 'src/censor_policy.dart';
export 'src/censors.dart';
export 'src/expiration_actions.dart';
export 'src/match_rules.dart';
export 'src/mode.dart';
export 'src/replay_strategy.dart';
export 'src/sp_vcr_adapter.dart';
export 'src/sp_vcr_client.dart';
export 'src/time_frame.dart';
export 'src/utilities.dart';
export 'src/vcr.dart';
export 'src/vcr_exception.dart';
