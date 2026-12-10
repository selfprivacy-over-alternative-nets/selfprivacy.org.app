import 'dart:async';
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'schema.graphql.dart';
import 'server_api.graphql.dart';

class Query$TorSettings {
  Query$TorSettings({
    required this.system,
    required this.services,
    this.$__typename = 'Query',
  });

  factory Query$TorSettings.fromJson(Map<String, dynamic> json) {
    final l$system = json['system'];
    final l$services = json['services'];
    final l$$__typename = json['__typename'];
    return Query$TorSettings(
      system: Query$TorSettings$system.fromJson(
        (l$system as Map<String, dynamic>),
      ),
      services: Query$TorSettings$services.fromJson(
        (l$services as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TorSettings$system system;

  final Query$TorSettings$services services;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$system = system;
    _resultData['system'] = l$system.toJson();
    final l$services = services;
    _resultData['services'] = l$services.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$system = system;
    final l$services = services;
    final l$$__typename = $__typename;
    return Object.hashAll([l$system, l$services, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TorSettings || runtimeType != other.runtimeType) {
      return false;
    }
    final l$system = system;
    final lOther$system = other.system;
    if (l$system != lOther$system) {
      return false;
    }
    final l$services = services;
    final lOther$services = other.services;
    if (l$services != lOther$services) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$TorSettings on Query$TorSettings {
  CopyWith$Query$TorSettings<Query$TorSettings> get copyWith =>
      CopyWith$Query$TorSettings(this, (i) => i);
}

abstract class CopyWith$Query$TorSettings<TRes> {
  factory CopyWith$Query$TorSettings(
    Query$TorSettings instance,
    TRes Function(Query$TorSettings) then,
  ) = _CopyWithImpl$Query$TorSettings;

  factory CopyWith$Query$TorSettings.stub(TRes res) =
      _CopyWithStubImpl$Query$TorSettings;

  TRes call({
    Query$TorSettings$system? system,
    Query$TorSettings$services? services,
    String? $__typename,
  });
  CopyWith$Query$TorSettings$system<TRes> get system;
  CopyWith$Query$TorSettings$services<TRes> get services;
}

class _CopyWithImpl$Query$TorSettings<TRes>
    implements CopyWith$Query$TorSettings<TRes> {
  _CopyWithImpl$Query$TorSettings(this._instance, this._then);

  final Query$TorSettings _instance;

  final TRes Function(Query$TorSettings) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? system = _undefined,
    Object? services = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TorSettings(
      system: system == _undefined || system == null
          ? _instance.system
          : (system as Query$TorSettings$system),
      services: services == _undefined || services == null
          ? _instance.services
          : (services as Query$TorSettings$services),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TorSettings$system<TRes> get system {
    final local$system = _instance.system;
    return CopyWith$Query$TorSettings$system(
      local$system,
      (e) => call(system: e),
    );
  }

  CopyWith$Query$TorSettings$services<TRes> get services {
    final local$services = _instance.services;
    return CopyWith$Query$TorSettings$services(
      local$services,
      (e) => call(services: e),
    );
  }
}

class _CopyWithStubImpl$Query$TorSettings<TRes>
    implements CopyWith$Query$TorSettings<TRes> {
  _CopyWithStubImpl$Query$TorSettings(this._res);

  TRes _res;

  call({
    Query$TorSettings$system? system,
    Query$TorSettings$services? services,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TorSettings$system<TRes> get system =>
      CopyWith$Query$TorSettings$system.stub(_res);

  CopyWith$Query$TorSettings$services<TRes> get services =>
      CopyWith$Query$TorSettings$services.stub(_res);
}

const documentNodeQueryTorSettings = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'TorSettings'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'system'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'settings'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'tor'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'enable'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'onionAddress'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: '__typename'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                          ],
                        ),
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: 'services'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'allServices'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'id'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'onionUrl'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$TorSettings _parserFn$Query$TorSettings(Map<String, dynamic> data) =>
    Query$TorSettings.fromJson(data);
typedef OnQueryComplete$Query$TorSettings =
    FutureOr<void> Function(Map<String, dynamic>?, Query$TorSettings?);

class Options$Query$TorSettings
    extends graphql.QueryOptions<Query$TorSettings> {
  Options$Query$TorSettings({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TorSettings? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$TorSettings? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$TorSettings(data),
               ),
         onError: onError,
         document: documentNodeQueryTorSettings,
         parserFn: _parserFn$Query$TorSettings,
       );

  final OnQueryComplete$Query$TorSettings? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$TorSettings
    extends graphql.WatchQueryOptions<Query$TorSettings> {
  WatchOptions$Query$TorSettings({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TorSettings? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryTorSettings,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$TorSettings,
       );
}

class FetchMoreOptions$Query$TorSettings extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$TorSettings({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryTorSettings);
}

extension ClientExtension$Query$TorSettings on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$TorSettings>> query$TorSettings([
    Options$Query$TorSettings? options,
  ]) async => await this.query(options ?? Options$Query$TorSettings());

  graphql.ObservableQuery<Query$TorSettings> watchQuery$TorSettings([
    WatchOptions$Query$TorSettings? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$TorSettings());

  void writeQuery$TorSettings({
    required Query$TorSettings data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryTorSettings),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$TorSettings? readQuery$TorSettings({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryTorSettings),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$TorSettings.fromJson(result);
  }
}

class Query$TorSettings$system {
  Query$TorSettings$system({
    required this.settings,
    this.$__typename = 'System',
  });

  factory Query$TorSettings$system.fromJson(Map<String, dynamic> json) {
    final l$settings = json['settings'];
    final l$$__typename = json['__typename'];
    return Query$TorSettings$system(
      settings: Query$TorSettings$system$settings.fromJson(
        (l$settings as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TorSettings$system$settings settings;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$settings = settings;
    _resultData['settings'] = l$settings.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$settings = settings;
    final l$$__typename = $__typename;
    return Object.hashAll([l$settings, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TorSettings$system ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$settings = settings;
    final lOther$settings = other.settings;
    if (l$settings != lOther$settings) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$TorSettings$system
    on Query$TorSettings$system {
  CopyWith$Query$TorSettings$system<Query$TorSettings$system> get copyWith =>
      CopyWith$Query$TorSettings$system(this, (i) => i);
}

abstract class CopyWith$Query$TorSettings$system<TRes> {
  factory CopyWith$Query$TorSettings$system(
    Query$TorSettings$system instance,
    TRes Function(Query$TorSettings$system) then,
  ) = _CopyWithImpl$Query$TorSettings$system;

  factory CopyWith$Query$TorSettings$system.stub(TRes res) =
      _CopyWithStubImpl$Query$TorSettings$system;

  TRes call({Query$TorSettings$system$settings? settings, String? $__typename});
  CopyWith$Query$TorSettings$system$settings<TRes> get settings;
}

class _CopyWithImpl$Query$TorSettings$system<TRes>
    implements CopyWith$Query$TorSettings$system<TRes> {
  _CopyWithImpl$Query$TorSettings$system(this._instance, this._then);

  final Query$TorSettings$system _instance;

  final TRes Function(Query$TorSettings$system) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? settings = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TorSettings$system(
      settings: settings == _undefined || settings == null
          ? _instance.settings
          : (settings as Query$TorSettings$system$settings),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TorSettings$system$settings<TRes> get settings {
    final local$settings = _instance.settings;
    return CopyWith$Query$TorSettings$system$settings(
      local$settings,
      (e) => call(settings: e),
    );
  }
}

class _CopyWithStubImpl$Query$TorSettings$system<TRes>
    implements CopyWith$Query$TorSettings$system<TRes> {
  _CopyWithStubImpl$Query$TorSettings$system(this._res);

  TRes _res;

  call({Query$TorSettings$system$settings? settings, String? $__typename}) =>
      _res;

  CopyWith$Query$TorSettings$system$settings<TRes> get settings =>
      CopyWith$Query$TorSettings$system$settings.stub(_res);
}

class Query$TorSettings$system$settings {
  Query$TorSettings$system$settings({
    required this.tor,
    this.$__typename = 'SystemSettings',
  });

  factory Query$TorSettings$system$settings.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$tor = json['tor'];
    final l$$__typename = json['__typename'];
    return Query$TorSettings$system$settings(
      tor: Query$TorSettings$system$settings$tor.fromJson(
        (l$tor as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TorSettings$system$settings$tor tor;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tor = tor;
    _resultData['tor'] = l$tor.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tor = tor;
    final l$$__typename = $__typename;
    return Object.hashAll([l$tor, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TorSettings$system$settings ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$tor = tor;
    final lOther$tor = other.tor;
    if (l$tor != lOther$tor) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$TorSettings$system$settings
    on Query$TorSettings$system$settings {
  CopyWith$Query$TorSettings$system$settings<Query$TorSettings$system$settings>
  get copyWith => CopyWith$Query$TorSettings$system$settings(this, (i) => i);
}

abstract class CopyWith$Query$TorSettings$system$settings<TRes> {
  factory CopyWith$Query$TorSettings$system$settings(
    Query$TorSettings$system$settings instance,
    TRes Function(Query$TorSettings$system$settings) then,
  ) = _CopyWithImpl$Query$TorSettings$system$settings;

  factory CopyWith$Query$TorSettings$system$settings.stub(TRes res) =
      _CopyWithStubImpl$Query$TorSettings$system$settings;

  TRes call({Query$TorSettings$system$settings$tor? tor, String? $__typename});
  CopyWith$Query$TorSettings$system$settings$tor<TRes> get tor;
}

class _CopyWithImpl$Query$TorSettings$system$settings<TRes>
    implements CopyWith$Query$TorSettings$system$settings<TRes> {
  _CopyWithImpl$Query$TorSettings$system$settings(this._instance, this._then);

  final Query$TorSettings$system$settings _instance;

  final TRes Function(Query$TorSettings$system$settings) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tor = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TorSettings$system$settings(
          tor: tor == _undefined || tor == null
              ? _instance.tor
              : (tor as Query$TorSettings$system$settings$tor),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$TorSettings$system$settings$tor<TRes> get tor {
    final local$tor = _instance.tor;
    return CopyWith$Query$TorSettings$system$settings$tor(
      local$tor,
      (e) => call(tor: e),
    );
  }
}

class _CopyWithStubImpl$Query$TorSettings$system$settings<TRes>
    implements CopyWith$Query$TorSettings$system$settings<TRes> {
  _CopyWithStubImpl$Query$TorSettings$system$settings(this._res);

  TRes _res;

  call({Query$TorSettings$system$settings$tor? tor, String? $__typename}) =>
      _res;

  CopyWith$Query$TorSettings$system$settings$tor<TRes> get tor =>
      CopyWith$Query$TorSettings$system$settings$tor.stub(_res);
}

class Query$TorSettings$system$settings$tor {
  Query$TorSettings$system$settings$tor({
    required this.enable,
    this.onionAddress,
    this.$__typename = 'TorSettings',
  });

  factory Query$TorSettings$system$settings$tor.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$enable = json['enable'];
    final l$onionAddress = json['onionAddress'];
    final l$$__typename = json['__typename'];
    return Query$TorSettings$system$settings$tor(
      enable: (l$enable as bool),
      onionAddress: (l$onionAddress as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool enable;

  final String? onionAddress;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$enable = enable;
    _resultData['enable'] = l$enable;
    final l$onionAddress = onionAddress;
    _resultData['onionAddress'] = l$onionAddress;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$enable = enable;
    final l$onionAddress = onionAddress;
    final l$$__typename = $__typename;
    return Object.hashAll([l$enable, l$onionAddress, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TorSettings$system$settings$tor ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$enable = enable;
    final lOther$enable = other.enable;
    if (l$enable != lOther$enable) {
      return false;
    }
    final l$onionAddress = onionAddress;
    final lOther$onionAddress = other.onionAddress;
    if (l$onionAddress != lOther$onionAddress) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$TorSettings$system$settings$tor
    on Query$TorSettings$system$settings$tor {
  CopyWith$Query$TorSettings$system$settings$tor<
    Query$TorSettings$system$settings$tor
  >
  get copyWith =>
      CopyWith$Query$TorSettings$system$settings$tor(this, (i) => i);
}

abstract class CopyWith$Query$TorSettings$system$settings$tor<TRes> {
  factory CopyWith$Query$TorSettings$system$settings$tor(
    Query$TorSettings$system$settings$tor instance,
    TRes Function(Query$TorSettings$system$settings$tor) then,
  ) = _CopyWithImpl$Query$TorSettings$system$settings$tor;

  factory CopyWith$Query$TorSettings$system$settings$tor.stub(TRes res) =
      _CopyWithStubImpl$Query$TorSettings$system$settings$tor;

  TRes call({bool? enable, String? onionAddress, String? $__typename});
}

class _CopyWithImpl$Query$TorSettings$system$settings$tor<TRes>
    implements CopyWith$Query$TorSettings$system$settings$tor<TRes> {
  _CopyWithImpl$Query$TorSettings$system$settings$tor(
    this._instance,
    this._then,
  );

  final Query$TorSettings$system$settings$tor _instance;

  final TRes Function(Query$TorSettings$system$settings$tor) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? enable = _undefined,
    Object? onionAddress = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TorSettings$system$settings$tor(
      enable: enable == _undefined || enable == null
          ? _instance.enable
          : (enable as bool),
      onionAddress: onionAddress == _undefined
          ? _instance.onionAddress
          : (onionAddress as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$TorSettings$system$settings$tor<TRes>
    implements CopyWith$Query$TorSettings$system$settings$tor<TRes> {
  _CopyWithStubImpl$Query$TorSettings$system$settings$tor(this._res);

  TRes _res;

  call({bool? enable, String? onionAddress, String? $__typename}) => _res;
}

class Query$TorSettings$services {
  Query$TorSettings$services({
    required this.allServices,
    this.$__typename = 'Services',
  });

  factory Query$TorSettings$services.fromJson(Map<String, dynamic> json) {
    final l$allServices = json['allServices'];
    final l$$__typename = json['__typename'];
    return Query$TorSettings$services(
      allServices: (l$allServices as List<dynamic>)
          .map(
            (e) => Query$TorSettings$services$allServices.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$TorSettings$services$allServices> allServices;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$allServices = allServices;
    _resultData['allServices'] = l$allServices.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$allServices = allServices;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$allServices.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TorSettings$services ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$allServices = allServices;
    final lOther$allServices = other.allServices;
    if (l$allServices.length != lOther$allServices.length) {
      return false;
    }
    for (int i = 0; i < l$allServices.length; i++) {
      final l$allServices$entry = l$allServices[i];
      final lOther$allServices$entry = lOther$allServices[i];
      if (l$allServices$entry != lOther$allServices$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$TorSettings$services
    on Query$TorSettings$services {
  CopyWith$Query$TorSettings$services<Query$TorSettings$services>
  get copyWith => CopyWith$Query$TorSettings$services(this, (i) => i);
}

abstract class CopyWith$Query$TorSettings$services<TRes> {
  factory CopyWith$Query$TorSettings$services(
    Query$TorSettings$services instance,
    TRes Function(Query$TorSettings$services) then,
  ) = _CopyWithImpl$Query$TorSettings$services;

  factory CopyWith$Query$TorSettings$services.stub(TRes res) =
      _CopyWithStubImpl$Query$TorSettings$services;

  TRes call({
    List<Query$TorSettings$services$allServices>? allServices,
    String? $__typename,
  });
  TRes allServices(
    Iterable<Query$TorSettings$services$allServices> Function(
      Iterable<
        CopyWith$Query$TorSettings$services$allServices<
          Query$TorSettings$services$allServices
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$TorSettings$services<TRes>
    implements CopyWith$Query$TorSettings$services<TRes> {
  _CopyWithImpl$Query$TorSettings$services(this._instance, this._then);

  final Query$TorSettings$services _instance;

  final TRes Function(Query$TorSettings$services) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? allServices = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TorSettings$services(
      allServices: allServices == _undefined || allServices == null
          ? _instance.allServices
          : (allServices as List<Query$TorSettings$services$allServices>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes allServices(
    Iterable<Query$TorSettings$services$allServices> Function(
      Iterable<
        CopyWith$Query$TorSettings$services$allServices<
          Query$TorSettings$services$allServices
        >
      >,
    )
    _fn,
  ) => call(
    allServices: _fn(
      _instance.allServices.map(
        (e) => CopyWith$Query$TorSettings$services$allServices(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$TorSettings$services<TRes>
    implements CopyWith$Query$TorSettings$services<TRes> {
  _CopyWithStubImpl$Query$TorSettings$services(this._res);

  TRes _res;

  call({
    List<Query$TorSettings$services$allServices>? allServices,
    String? $__typename,
  }) => _res;

  allServices(_fn) => _res;
}

class Query$TorSettings$services$allServices {
  Query$TorSettings$services$allServices({
    required this.id,
    this.onionUrl,
    this.$__typename = 'Service',
  });

  factory Query$TorSettings$services$allServices.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$onionUrl = json['onionUrl'];
    final l$$__typename = json['__typename'];
    return Query$TorSettings$services$allServices(
      id: (l$id as String),
      onionUrl: (l$onionUrl as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? onionUrl;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$onionUrl = onionUrl;
    _resultData['onionUrl'] = l$onionUrl;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$onionUrl = onionUrl;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$onionUrl, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TorSettings$services$allServices ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$onionUrl = onionUrl;
    final lOther$onionUrl = other.onionUrl;
    if (l$onionUrl != lOther$onionUrl) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$TorSettings$services$allServices
    on Query$TorSettings$services$allServices {
  CopyWith$Query$TorSettings$services$allServices<
    Query$TorSettings$services$allServices
  >
  get copyWith =>
      CopyWith$Query$TorSettings$services$allServices(this, (i) => i);
}

abstract class CopyWith$Query$TorSettings$services$allServices<TRes> {
  factory CopyWith$Query$TorSettings$services$allServices(
    Query$TorSettings$services$allServices instance,
    TRes Function(Query$TorSettings$services$allServices) then,
  ) = _CopyWithImpl$Query$TorSettings$services$allServices;

  factory CopyWith$Query$TorSettings$services$allServices.stub(TRes res) =
      _CopyWithStubImpl$Query$TorSettings$services$allServices;

  TRes call({String? id, String? onionUrl, String? $__typename});
}

class _CopyWithImpl$Query$TorSettings$services$allServices<TRes>
    implements CopyWith$Query$TorSettings$services$allServices<TRes> {
  _CopyWithImpl$Query$TorSettings$services$allServices(
    this._instance,
    this._then,
  );

  final Query$TorSettings$services$allServices _instance;

  final TRes Function(Query$TorSettings$services$allServices) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? onionUrl = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TorSettings$services$allServices(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      onionUrl: onionUrl == _undefined
          ? _instance.onionUrl
          : (onionUrl as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$TorSettings$services$allServices<TRes>
    implements CopyWith$Query$TorSettings$services$allServices<TRes> {
  _CopyWithStubImpl$Query$TorSettings$services$allServices(this._res);

  TRes _res;

  call({String? id, String? onionUrl, String? $__typename}) => _res;
}

class Variables$Mutation$ChangeTorSettings {
  factory Variables$Mutation$ChangeTorSettings({
    required Input$TorSettingsInput settings,
  }) => Variables$Mutation$ChangeTorSettings._({r'settings': settings});

  Variables$Mutation$ChangeTorSettings._(this._$data);

  factory Variables$Mutation$ChangeTorSettings.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$settings = data['settings'];
    result$data['settings'] = Input$TorSettingsInput.fromJson(
      (l$settings as Map<String, dynamic>),
    );
    return Variables$Mutation$ChangeTorSettings._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TorSettingsInput get settings =>
      (_$data['settings'] as Input$TorSettingsInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$settings = settings;
    result$data['settings'] = l$settings.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$ChangeTorSettings<
    Variables$Mutation$ChangeTorSettings
  >
  get copyWith => CopyWith$Variables$Mutation$ChangeTorSettings(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ChangeTorSettings ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$settings = settings;
    final lOther$settings = other.settings;
    if (l$settings != lOther$settings) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$settings = settings;
    return Object.hashAll([l$settings]);
  }
}

abstract class CopyWith$Variables$Mutation$ChangeTorSettings<TRes> {
  factory CopyWith$Variables$Mutation$ChangeTorSettings(
    Variables$Mutation$ChangeTorSettings instance,
    TRes Function(Variables$Mutation$ChangeTorSettings) then,
  ) = _CopyWithImpl$Variables$Mutation$ChangeTorSettings;

  factory CopyWith$Variables$Mutation$ChangeTorSettings.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ChangeTorSettings;

  TRes call({Input$TorSettingsInput? settings});
}

class _CopyWithImpl$Variables$Mutation$ChangeTorSettings<TRes>
    implements CopyWith$Variables$Mutation$ChangeTorSettings<TRes> {
  _CopyWithImpl$Variables$Mutation$ChangeTorSettings(
    this._instance,
    this._then,
  );

  final Variables$Mutation$ChangeTorSettings _instance;

  final TRes Function(Variables$Mutation$ChangeTorSettings) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? settings = _undefined}) => _then(
    Variables$Mutation$ChangeTorSettings._({
      ..._instance._$data,
      if (settings != _undefined && settings != null)
        'settings': (settings as Input$TorSettingsInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ChangeTorSettings<TRes>
    implements CopyWith$Variables$Mutation$ChangeTorSettings<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ChangeTorSettings(this._res);

  TRes _res;

  call({Input$TorSettingsInput? settings}) => _res;
}

class Mutation$ChangeTorSettings {
  Mutation$ChangeTorSettings({
    required this.system,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ChangeTorSettings.fromJson(Map<String, dynamic> json) {
    final l$system = json['system'];
    final l$$__typename = json['__typename'];
    return Mutation$ChangeTorSettings(
      system: Mutation$ChangeTorSettings$system.fromJson(
        (l$system as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$ChangeTorSettings$system system;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$system = system;
    _resultData['system'] = l$system.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$system = system;
    final l$$__typename = $__typename;
    return Object.hashAll([l$system, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ChangeTorSettings ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$system = system;
    final lOther$system = other.system;
    if (l$system != lOther$system) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$ChangeTorSettings
    on Mutation$ChangeTorSettings {
  CopyWith$Mutation$ChangeTorSettings<Mutation$ChangeTorSettings>
  get copyWith => CopyWith$Mutation$ChangeTorSettings(this, (i) => i);
}

abstract class CopyWith$Mutation$ChangeTorSettings<TRes> {
  factory CopyWith$Mutation$ChangeTorSettings(
    Mutation$ChangeTorSettings instance,
    TRes Function(Mutation$ChangeTorSettings) then,
  ) = _CopyWithImpl$Mutation$ChangeTorSettings;

  factory CopyWith$Mutation$ChangeTorSettings.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ChangeTorSettings;

  TRes call({Mutation$ChangeTorSettings$system? system, String? $__typename});
  CopyWith$Mutation$ChangeTorSettings$system<TRes> get system;
}

class _CopyWithImpl$Mutation$ChangeTorSettings<TRes>
    implements CopyWith$Mutation$ChangeTorSettings<TRes> {
  _CopyWithImpl$Mutation$ChangeTorSettings(this._instance, this._then);

  final Mutation$ChangeTorSettings _instance;

  final TRes Function(Mutation$ChangeTorSettings) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? system = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$ChangeTorSettings(
          system: system == _undefined || system == null
              ? _instance.system
              : (system as Mutation$ChangeTorSettings$system),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Mutation$ChangeTorSettings$system<TRes> get system {
    final local$system = _instance.system;
    return CopyWith$Mutation$ChangeTorSettings$system(
      local$system,
      (e) => call(system: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$ChangeTorSettings<TRes>
    implements CopyWith$Mutation$ChangeTorSettings<TRes> {
  _CopyWithStubImpl$Mutation$ChangeTorSettings(this._res);

  TRes _res;

  call({Mutation$ChangeTorSettings$system? system, String? $__typename}) =>
      _res;

  CopyWith$Mutation$ChangeTorSettings$system<TRes> get system =>
      CopyWith$Mutation$ChangeTorSettings$system.stub(_res);
}

const documentNodeMutationChangeTorSettings = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ChangeTorSettings'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'settings')),
          type: NamedTypeNode(
            name: NameNode(value: 'TorSettingsInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'system'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'changeTorSettings'),
                  alias: null,
                  arguments: [
                    ArgumentNode(
                      name: NameNode(value: 'settings'),
                      value: VariableNode(name: NameNode(value: 'settings')),
                    ),
                  ],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'basicMutationReturnFields'),
                        directives: [],
                      ),
                      FieldNode(
                        name: NameNode(value: 'enable'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'onionAddress'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionbasicMutationReturnFields,
  ],
);
Mutation$ChangeTorSettings _parserFn$Mutation$ChangeTorSettings(
  Map<String, dynamic> data,
) => Mutation$ChangeTorSettings.fromJson(data);
typedef OnMutationCompleted$Mutation$ChangeTorSettings =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$ChangeTorSettings?);

class Options$Mutation$ChangeTorSettings
    extends graphql.MutationOptions<Mutation$ChangeTorSettings> {
  Options$Mutation$ChangeTorSettings({
    String? operationName,
    required Variables$Mutation$ChangeTorSettings variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ChangeTorSettings? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ChangeTorSettings? onCompleted,
    graphql.OnMutationUpdate<Mutation$ChangeTorSettings>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$ChangeTorSettings(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationChangeTorSettings,
         parserFn: _parserFn$Mutation$ChangeTorSettings,
       );

  final OnMutationCompleted$Mutation$ChangeTorSettings? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ChangeTorSettings
    extends graphql.WatchQueryOptions<Mutation$ChangeTorSettings> {
  WatchOptions$Mutation$ChangeTorSettings({
    String? operationName,
    required Variables$Mutation$ChangeTorSettings variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ChangeTorSettings? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationChangeTorSettings,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ChangeTorSettings,
       );
}

extension ClientExtension$Mutation$ChangeTorSettings on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ChangeTorSettings>>
  mutate$ChangeTorSettings(Options$Mutation$ChangeTorSettings options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$ChangeTorSettings>
  watchMutation$ChangeTorSettings(
    WatchOptions$Mutation$ChangeTorSettings options,
  ) => this.watchMutation(options);
}

class Mutation$ChangeTorSettings$system {
  Mutation$ChangeTorSettings$system({
    required this.changeTorSettings,
    this.$__typename = 'SystemMutations',
  });

  factory Mutation$ChangeTorSettings$system.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$changeTorSettings = json['changeTorSettings'];
    final l$$__typename = json['__typename'];
    return Mutation$ChangeTorSettings$system(
      changeTorSettings:
          Mutation$ChangeTorSettings$system$changeTorSettings.fromJson(
            (l$changeTorSettings as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$ChangeTorSettings$system$changeTorSettings changeTorSettings;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$changeTorSettings = changeTorSettings;
    _resultData['changeTorSettings'] = l$changeTorSettings.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$changeTorSettings = changeTorSettings;
    final l$$__typename = $__typename;
    return Object.hashAll([l$changeTorSettings, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ChangeTorSettings$system ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$changeTorSettings = changeTorSettings;
    final lOther$changeTorSettings = other.changeTorSettings;
    if (l$changeTorSettings != lOther$changeTorSettings) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$ChangeTorSettings$system
    on Mutation$ChangeTorSettings$system {
  CopyWith$Mutation$ChangeTorSettings$system<Mutation$ChangeTorSettings$system>
  get copyWith => CopyWith$Mutation$ChangeTorSettings$system(this, (i) => i);
}

abstract class CopyWith$Mutation$ChangeTorSettings$system<TRes> {
  factory CopyWith$Mutation$ChangeTorSettings$system(
    Mutation$ChangeTorSettings$system instance,
    TRes Function(Mutation$ChangeTorSettings$system) then,
  ) = _CopyWithImpl$Mutation$ChangeTorSettings$system;

  factory CopyWith$Mutation$ChangeTorSettings$system.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ChangeTorSettings$system;

  TRes call({
    Mutation$ChangeTorSettings$system$changeTorSettings? changeTorSettings,
    String? $__typename,
  });
  CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<TRes>
  get changeTorSettings;
}

class _CopyWithImpl$Mutation$ChangeTorSettings$system<TRes>
    implements CopyWith$Mutation$ChangeTorSettings$system<TRes> {
  _CopyWithImpl$Mutation$ChangeTorSettings$system(this._instance, this._then);

  final Mutation$ChangeTorSettings$system _instance;

  final TRes Function(Mutation$ChangeTorSettings$system) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? changeTorSettings = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ChangeTorSettings$system(
      changeTorSettings:
          changeTorSettings == _undefined || changeTorSettings == null
          ? _instance.changeTorSettings
          : (changeTorSettings
                as Mutation$ChangeTorSettings$system$changeTorSettings),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<TRes>
  get changeTorSettings {
    final local$changeTorSettings = _instance.changeTorSettings;
    return CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings(
      local$changeTorSettings,
      (e) => call(changeTorSettings: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$ChangeTorSettings$system<TRes>
    implements CopyWith$Mutation$ChangeTorSettings$system<TRes> {
  _CopyWithStubImpl$Mutation$ChangeTorSettings$system(this._res);

  TRes _res;

  call({
    Mutation$ChangeTorSettings$system$changeTorSettings? changeTorSettings,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<TRes>
  get changeTorSettings =>
      CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings.stub(_res);
}

class Mutation$ChangeTorSettings$system$changeTorSettings
    implements Fragment$basicMutationReturnFields$$TorSettingsMutationReturn {
  Mutation$ChangeTorSettings$system$changeTorSettings({
    required this.code,
    required this.message,
    required this.success,
    this.$__typename = 'TorSettingsMutationReturn',
    required this.enable,
    this.onionAddress,
  });

  factory Mutation$ChangeTorSettings$system$changeTorSettings.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$code = json['code'];
    final l$message = json['message'];
    final l$success = json['success'];
    final l$$__typename = json['__typename'];
    final l$enable = json['enable'];
    final l$onionAddress = json['onionAddress'];
    return Mutation$ChangeTorSettings$system$changeTorSettings(
      code: (l$code as int),
      message: (l$message as String),
      success: (l$success as bool),
      $__typename: (l$$__typename as String),
      enable: (l$enable as bool),
      onionAddress: (l$onionAddress as String?),
    );
  }

  final int code;

  final String message;

  final bool success;

  final String $__typename;

  final bool enable;

  final String? onionAddress;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$code = code;
    _resultData['code'] = l$code;
    final l$message = message;
    _resultData['message'] = l$message;
    final l$success = success;
    _resultData['success'] = l$success;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$enable = enable;
    _resultData['enable'] = l$enable;
    final l$onionAddress = onionAddress;
    _resultData['onionAddress'] = l$onionAddress;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$code = code;
    final l$message = message;
    final l$success = success;
    final l$$__typename = $__typename;
    final l$enable = enable;
    final l$onionAddress = onionAddress;
    return Object.hashAll([
      l$code,
      l$message,
      l$success,
      l$$__typename,
      l$enable,
      l$onionAddress,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ChangeTorSettings$system$changeTorSettings ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$code = code;
    final lOther$code = other.code;
    if (l$code != lOther$code) {
      return false;
    }
    final l$message = message;
    final lOther$message = other.message;
    if (l$message != lOther$message) {
      return false;
    }
    final l$success = success;
    final lOther$success = other.success;
    if (l$success != lOther$success) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$enable = enable;
    final lOther$enable = other.enable;
    if (l$enable != lOther$enable) {
      return false;
    }
    final l$onionAddress = onionAddress;
    final lOther$onionAddress = other.onionAddress;
    if (l$onionAddress != lOther$onionAddress) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$ChangeTorSettings$system$changeTorSettings
    on Mutation$ChangeTorSettings$system$changeTorSettings {
  CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<
    Mutation$ChangeTorSettings$system$changeTorSettings
  >
  get copyWith => CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<
  TRes
> {
  factory CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings(
    Mutation$ChangeTorSettings$system$changeTorSettings instance,
    TRes Function(Mutation$ChangeTorSettings$system$changeTorSettings) then,
  ) = _CopyWithImpl$Mutation$ChangeTorSettings$system$changeTorSettings;

  factory CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$ChangeTorSettings$system$changeTorSettings;

  TRes call({
    int? code,
    String? message,
    bool? success,
    String? $__typename,
    bool? enable,
    String? onionAddress,
  });
}

class _CopyWithImpl$Mutation$ChangeTorSettings$system$changeTorSettings<TRes>
    implements
        CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<TRes> {
  _CopyWithImpl$Mutation$ChangeTorSettings$system$changeTorSettings(
    this._instance,
    this._then,
  );

  final Mutation$ChangeTorSettings$system$changeTorSettings _instance;

  final TRes Function(Mutation$ChangeTorSettings$system$changeTorSettings)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? code = _undefined,
    Object? message = _undefined,
    Object? success = _undefined,
    Object? $__typename = _undefined,
    Object? enable = _undefined,
    Object? onionAddress = _undefined,
  }) => _then(
    Mutation$ChangeTorSettings$system$changeTorSettings(
      code: code == _undefined || code == null ? _instance.code : (code as int),
      message: message == _undefined || message == null
          ? _instance.message
          : (message as String),
      success: success == _undefined || success == null
          ? _instance.success
          : (success as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
      enable: enable == _undefined || enable == null
          ? _instance.enable
          : (enable as bool),
      onionAddress: onionAddress == _undefined
          ? _instance.onionAddress
          : (onionAddress as String?),
    ),
  );
}

class _CopyWithStubImpl$Mutation$ChangeTorSettings$system$changeTorSettings<
  TRes
>
    implements
        CopyWith$Mutation$ChangeTorSettings$system$changeTorSettings<TRes> {
  _CopyWithStubImpl$Mutation$ChangeTorSettings$system$changeTorSettings(
    this._res,
  );

  TRes _res;

  call({
    int? code,
    String? message,
    bool? success,
    String? $__typename,
    bool? enable,
    String? onionAddress,
  }) => _res;
}
