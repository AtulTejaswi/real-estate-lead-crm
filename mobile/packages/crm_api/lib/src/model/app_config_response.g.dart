// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AppConfigResponsePlatformEnum _$appConfigResponsePlatformEnum_ANDROID =
    const AppConfigResponsePlatformEnum._('ANDROID');
const AppConfigResponsePlatformEnum _$appConfigResponsePlatformEnum_IOS =
    const AppConfigResponsePlatformEnum._('IOS');
const AppConfigResponsePlatformEnum _$appConfigResponsePlatformEnum_WEB =
    const AppConfigResponsePlatformEnum._('WEB');

AppConfigResponsePlatformEnum _$appConfigResponsePlatformEnumValueOf(
  String name,
) {
  switch (name) {
    case 'ANDROID':
      return _$appConfigResponsePlatformEnum_ANDROID;
    case 'IOS':
      return _$appConfigResponsePlatformEnum_IOS;
    case 'WEB':
      return _$appConfigResponsePlatformEnum_WEB;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AppConfigResponsePlatformEnum>
_$appConfigResponsePlatformEnumValues = BuiltSet<AppConfigResponsePlatformEnum>(
  const <AppConfigResponsePlatformEnum>[
    _$appConfigResponsePlatformEnum_ANDROID,
    _$appConfigResponsePlatformEnum_IOS,
    _$appConfigResponsePlatformEnum_WEB,
  ],
);

Serializer<AppConfigResponsePlatformEnum>
_$appConfigResponsePlatformEnumSerializer =
    _$AppConfigResponsePlatformEnumSerializer();

class _$AppConfigResponsePlatformEnumSerializer
    implements PrimitiveSerializer<AppConfigResponsePlatformEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ANDROID': 'ANDROID',
    'IOS': 'IOS',
    'WEB': 'WEB',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ANDROID': 'ANDROID',
    'IOS': 'IOS',
    'WEB': 'WEB',
  };

  @override
  final Iterable<Type> types = const <Type>[AppConfigResponsePlatformEnum];
  @override
  final String wireName = 'AppConfigResponsePlatformEnum';

  @override
  Object serialize(
    Serializers serializers,
    AppConfigResponsePlatformEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  AppConfigResponsePlatformEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => AppConfigResponsePlatformEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$AppConfigResponse extends AppConfigResponse {
  @override
  final AppConfigResponsePlatformEnum platform;
  @override
  final String minimumSupportedVersion;
  @override
  final String latestVersion;
  @override
  final bool updateRequired;
  @override
  final String? updateMessage;
  @override
  final String? supportContact;
  @override
  final String? helpUrl;

  factory _$AppConfigResponse([
    void Function(AppConfigResponseBuilder)? updates,
  ]) => (AppConfigResponseBuilder()..update(updates))._build();

  _$AppConfigResponse._({
    required this.platform,
    required this.minimumSupportedVersion,
    required this.latestVersion,
    required this.updateRequired,
    this.updateMessage,
    this.supportContact,
    this.helpUrl,
  }) : super._();
  @override
  AppConfigResponse rebuild(void Function(AppConfigResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AppConfigResponseBuilder toBuilder() =>
      AppConfigResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AppConfigResponse &&
        platform == other.platform &&
        minimumSupportedVersion == other.minimumSupportedVersion &&
        latestVersion == other.latestVersion &&
        updateRequired == other.updateRequired &&
        updateMessage == other.updateMessage &&
        supportContact == other.supportContact &&
        helpUrl == other.helpUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jc(_$hash, minimumSupportedVersion.hashCode);
    _$hash = $jc(_$hash, latestVersion.hashCode);
    _$hash = $jc(_$hash, updateRequired.hashCode);
    _$hash = $jc(_$hash, updateMessage.hashCode);
    _$hash = $jc(_$hash, supportContact.hashCode);
    _$hash = $jc(_$hash, helpUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AppConfigResponse')
          ..add('platform', platform)
          ..add('minimumSupportedVersion', minimumSupportedVersion)
          ..add('latestVersion', latestVersion)
          ..add('updateRequired', updateRequired)
          ..add('updateMessage', updateMessage)
          ..add('supportContact', supportContact)
          ..add('helpUrl', helpUrl))
        .toString();
  }
}

class AppConfigResponseBuilder
    implements Builder<AppConfigResponse, AppConfigResponseBuilder> {
  _$AppConfigResponse? _$v;

  AppConfigResponsePlatformEnum? _platform;
  AppConfigResponsePlatformEnum? get platform => _$this._platform;
  set platform(AppConfigResponsePlatformEnum? platform) =>
      _$this._platform = platform;

  String? _minimumSupportedVersion;
  String? get minimumSupportedVersion => _$this._minimumSupportedVersion;
  set minimumSupportedVersion(String? minimumSupportedVersion) =>
      _$this._minimumSupportedVersion = minimumSupportedVersion;

  String? _latestVersion;
  String? get latestVersion => _$this._latestVersion;
  set latestVersion(String? latestVersion) =>
      _$this._latestVersion = latestVersion;

  bool? _updateRequired;
  bool? get updateRequired => _$this._updateRequired;
  set updateRequired(bool? updateRequired) =>
      _$this._updateRequired = updateRequired;

  String? _updateMessage;
  String? get updateMessage => _$this._updateMessage;
  set updateMessage(String? updateMessage) =>
      _$this._updateMessage = updateMessage;

  String? _supportContact;
  String? get supportContact => _$this._supportContact;
  set supportContact(String? supportContact) =>
      _$this._supportContact = supportContact;

  String? _helpUrl;
  String? get helpUrl => _$this._helpUrl;
  set helpUrl(String? helpUrl) => _$this._helpUrl = helpUrl;

  AppConfigResponseBuilder() {
    AppConfigResponse._defaults(this);
  }

  AppConfigResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _platform = $v.platform;
      _minimumSupportedVersion = $v.minimumSupportedVersion;
      _latestVersion = $v.latestVersion;
      _updateRequired = $v.updateRequired;
      _updateMessage = $v.updateMessage;
      _supportContact = $v.supportContact;
      _helpUrl = $v.helpUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AppConfigResponse other) {
    _$v = other as _$AppConfigResponse;
  }

  @override
  void update(void Function(AppConfigResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AppConfigResponse build() => _build();

  _$AppConfigResponse _build() {
    final _$result =
        _$v ??
        _$AppConfigResponse._(
          platform: BuiltValueNullFieldError.checkNotNull(
            platform,
            r'AppConfigResponse',
            'platform',
          ),
          minimumSupportedVersion: BuiltValueNullFieldError.checkNotNull(
            minimumSupportedVersion,
            r'AppConfigResponse',
            'minimumSupportedVersion',
          ),
          latestVersion: BuiltValueNullFieldError.checkNotNull(
            latestVersion,
            r'AppConfigResponse',
            'latestVersion',
          ),
          updateRequired: BuiltValueNullFieldError.checkNotNull(
            updateRequired,
            r'AppConfigResponse',
            'updateRequired',
          ),
          updateMessage: updateMessage,
          supportContact: supportContact,
          helpUrl: helpUrl,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
