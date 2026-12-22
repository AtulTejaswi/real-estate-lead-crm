// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_patch_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettingsPatchRequest extends SettingsPatchRequest {
  @override
  final String? businessName;
  @override
  final String? timezone;
  @override
  final String? currency;
  @override
  final int? retentionMonths;
  @override
  final RoundRobinScope? roundRobinScope;
  @override
  final bool? lostRequiresReason;
  @override
  final String? supportContact;
  @override
  final String? helpText;

  factory _$SettingsPatchRequest([
    void Function(SettingsPatchRequestBuilder)? updates,
  ]) => (SettingsPatchRequestBuilder()..update(updates))._build();

  _$SettingsPatchRequest._({
    this.businessName,
    this.timezone,
    this.currency,
    this.retentionMonths,
    this.roundRobinScope,
    this.lostRequiresReason,
    this.supportContact,
    this.helpText,
  }) : super._();
  @override
  SettingsPatchRequest rebuild(
    void Function(SettingsPatchRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SettingsPatchRequestBuilder toBuilder() =>
      SettingsPatchRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettingsPatchRequest &&
        businessName == other.businessName &&
        timezone == other.timezone &&
        currency == other.currency &&
        retentionMonths == other.retentionMonths &&
        roundRobinScope == other.roundRobinScope &&
        lostRequiresReason == other.lostRequiresReason &&
        supportContact == other.supportContact &&
        helpText == other.helpText;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessName.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, retentionMonths.hashCode);
    _$hash = $jc(_$hash, roundRobinScope.hashCode);
    _$hash = $jc(_$hash, lostRequiresReason.hashCode);
    _$hash = $jc(_$hash, supportContact.hashCode);
    _$hash = $jc(_$hash, helpText.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettingsPatchRequest')
          ..add('businessName', businessName)
          ..add('timezone', timezone)
          ..add('currency', currency)
          ..add('retentionMonths', retentionMonths)
          ..add('roundRobinScope', roundRobinScope)
          ..add('lostRequiresReason', lostRequiresReason)
          ..add('supportContact', supportContact)
          ..add('helpText', helpText))
        .toString();
  }
}

class SettingsPatchRequestBuilder
    implements Builder<SettingsPatchRequest, SettingsPatchRequestBuilder> {
  _$SettingsPatchRequest? _$v;

  String? _businessName;
  String? get businessName => _$this._businessName;
  set businessName(String? businessName) => _$this._businessName = businessName;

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

  SettingsPatchRequestBuilder() {
    SettingsPatchRequest._defaults(this);
  }

  SettingsPatchRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessName = $v.businessName;
      _timezone = $v.timezone;
      _currency = $v.currency;
      _retentionMonths = $v.retentionMonths;
      _roundRobinScope = $v.roundRobinScope;
      _lostRequiresReason = $v.lostRequiresReason;
      _supportContact = $v.supportContact;
      _helpText = $v.helpText;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettingsPatchRequest other) {
    _$v = other as _$SettingsPatchRequest;
  }

  @override
  void update(void Function(SettingsPatchRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettingsPatchRequest build() => _build();

  _$SettingsPatchRequest _build() {
    final _$result =
        _$v ??
        _$SettingsPatchRequest._(
          businessName: businessName,
          timezone: timezone,
          currency: currency,
          retentionMonths: retentionMonths,
          roundRobinScope: roundRobinScope,
          lostRequiresReason: lostRequiresReason,
          supportContact: supportContact,
          helpText: helpText,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
