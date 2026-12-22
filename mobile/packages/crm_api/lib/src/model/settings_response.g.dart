// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettingsResponse extends SettingsResponse {
  @override
  final String businessName;
  @override
  final String? logoAttachmentId;
  @override
  final String timezone;
  @override
  final String currency;
  @override
  final int retentionMonths;
  @override
  final RoundRobinScope roundRobinScope;
  @override
  final bool lostRequiresReason;
  @override
  final String? supportContact;
  @override
  final String? helpText;
  @override
  final int? version;

  factory _$SettingsResponse([
    void Function(SettingsResponseBuilder)? updates,
  ]) => (SettingsResponseBuilder()..update(updates))._build();

  _$SettingsResponse._({
    required this.businessName,
    this.logoAttachmentId,
    required this.timezone,
    required this.currency,
    required this.retentionMonths,
    required this.roundRobinScope,
    required this.lostRequiresReason,
    this.supportContact,
    this.helpText,
    this.version,
  }) : super._();
  @override
  SettingsResponse rebuild(void Function(SettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettingsResponseBuilder toBuilder() =>
      SettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettingsResponse &&
        businessName == other.businessName &&
        logoAttachmentId == other.logoAttachmentId &&
        timezone == other.timezone &&
        currency == other.currency &&
        retentionMonths == other.retentionMonths &&
        roundRobinScope == other.roundRobinScope &&
        lostRequiresReason == other.lostRequiresReason &&
        supportContact == other.supportContact &&
        helpText == other.helpText &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessName.hashCode);
    _$hash = $jc(_$hash, logoAttachmentId.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, retentionMonths.hashCode);
    _$hash = $jc(_$hash, roundRobinScope.hashCode);
    _$hash = $jc(_$hash, lostRequiresReason.hashCode);
    _$hash = $jc(_$hash, supportContact.hashCode);
    _$hash = $jc(_$hash, helpText.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettingsResponse')
          ..add('businessName', businessName)
          ..add('logoAttachmentId', logoAttachmentId)
          ..add('timezone', timezone)
          ..add('currency', currency)
          ..add('retentionMonths', retentionMonths)
          ..add('roundRobinScope', roundRobinScope)
          ..add('lostRequiresReason', lostRequiresReason)
          ..add('supportContact', supportContact)
          ..add('helpText', helpText)
          ..add('version', version))
        .toString();
  }
}

class SettingsResponseBuilder
    implements Builder<SettingsResponse, SettingsResponseBuilder> {
  _$SettingsResponse? _$v;

  String? _businessName;
  String? get businessName => _$this._businessName;
  set businessName(String? businessName) => _$this._businessName = businessName;

  String? _logoAttachmentId;
  String? get logoAttachmentId => _$this._logoAttachmentId;
  set logoAttachmentId(String? logoAttachmentId) =>
      _$this._logoAttachmentId = logoAttachmentId;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  int? _retentionMonths;
  int? get retentionMonths => _$this._retentionMonths;
  set retentionMonths(int? retentionMonths) =>
      _$this._retentionMonths = retentionMonths;

  RoundRobinScope? _roundRobinScope;
  RoundRobinScope? get roundRobinScope => _$this._roundRobinScope;
  set roundRobinScope(RoundRobinScope? roundRobinScope) =>
      _$this._roundRobinScope = roundRobinScope;

  bool? _lostRequiresReason;
  bool? get lostRequiresReason => _$this._lostRequiresReason;
  set lostRequiresReason(bool? lostRequiresReason) =>
      _$this._lostRequiresReason = lostRequiresReason;

  String? _supportContact;
  String? get supportContact => _$this._supportContact;
  set supportContact(String? supportContact) =>
      _$this._supportContact = supportContact;

  String? _helpText;
  String? get helpText => _$this._helpText;
  set helpText(String? helpText) => _$this._helpText = helpText;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  SettingsResponseBuilder() {
    SettingsResponse._defaults(this);
  }

  SettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessName = $v.businessName;
      _logoAttachmentId = $v.logoAttachmentId;
      _timezone = $v.timezone;
      _currency = $v.currency;
      _retentionMonths = $v.retentionMonths;
      _roundRobinScope = $v.roundRobinScope;
      _lostRequiresReason = $v.lostRequiresReason;
      _supportContact = $v.supportContact;
      _helpText = $v.helpText;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettingsResponse other) {
    _$v = other as _$SettingsResponse;
  }

  @override
  void update(void Function(SettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettingsResponse build() => _build();

  _$SettingsResponse _build() {
    final _$result =
        _$v ??
        _$SettingsResponse._(
          businessName: BuiltValueNullFieldError.checkNotNull(
            businessName,
            r'SettingsResponse',
            'businessName',
          ),
          logoAttachmentId: logoAttachmentId,
          timezone: BuiltValueNullFieldError.checkNotNull(
            timezone,
            r'SettingsResponse',
            'timezone',
          ),
          currency: BuiltValueNullFieldError.checkNotNull(
            currency,
            r'SettingsResponse',
            'currency',
          ),
          retentionMonths: BuiltValueNullFieldError.checkNotNull(
            retentionMonths,
            r'SettingsResponse',
            'retentionMonths',
          ),
          roundRobinScope: BuiltValueNullFieldError.checkNotNull(
            roundRobinScope,
            r'SettingsResponse',
            'roundRobinScope',
          ),
          lostRequiresReason: BuiltValueNullFieldError.checkNotNull(
            lostRequiresReason,
            r'SettingsResponse',
            'lostRequiresReason',
          ),
          supportContact: supportContact,
          helpText: helpText,
          version: version,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
