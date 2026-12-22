// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_request_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyRequestCreateRequest extends PrivacyRequestCreateRequest {
  @override
  final PrivacyRequestType type;
  @override
  final String subjectName;
  @override
  final String? subjectPhone;
  @override
  final String? subjectEmail;
  @override
  final String? details;

  factory _$PrivacyRequestCreateRequest([
    void Function(PrivacyRequestCreateRequestBuilder)? updates,
  ]) => (PrivacyRequestCreateRequestBuilder()..update(updates))._build();

  _$PrivacyRequestCreateRequest._({
    required this.type,
    required this.subjectName,
    this.subjectPhone,
    this.subjectEmail,
    this.details,
  }) : super._();
  @override
  PrivacyRequestCreateRequest rebuild(
    void Function(PrivacyRequestCreateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  PrivacyRequestCreateRequestBuilder toBuilder() =>
      PrivacyRequestCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyRequestCreateRequest &&
        type == other.type &&
        subjectName == other.subjectName &&
        subjectPhone == other.subjectPhone &&
        subjectEmail == other.subjectEmail &&
        details == other.details;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, subjectName.hashCode);
    _$hash = $jc(_$hash, subjectPhone.hashCode);
    _$hash = $jc(_$hash, subjectEmail.hashCode);
    _$hash = $jc(_$hash, details.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyRequestCreateRequest')
          ..add('type', type)
          ..add('subjectName', subjectName)
          ..add('subjectPhone', subjectPhone)
          ..add('subjectEmail', subjectEmail)
          ..add('details', details))
        .toString();
  }
}

class PrivacyRequestCreateRequestBuilder
    implements
        Builder<
          PrivacyRequestCreateRequest,
          PrivacyRequestCreateRequestBuilder
        > {
  _$PrivacyRequestCreateRequest? _$v;

  PrivacyRequestType? _type;
  PrivacyRequestType? get type => _$this._type;
  set type(PrivacyRequestType? type) => _$this._type = type;

  String? _subjectName;
  String? get subjectName => _$this._subjectName;
  set subjectName(String? subjectName) => _$this._subjectName = subjectName;

  String? _subjectPhone;
  String? get subjectPhone => _$this._subjectPhone;
  set subjectPhone(String? subjectPhone) => _$this._subjectPhone = subjectPhone;

  String? _subjectEmail;
  String? get subjectEmail => _$this._subjectEmail;
  set subjectEmail(String? subjectEmail) => _$this._subjectEmail = subjectEmail;

  String? _details;
  String? get details => _$this._details;
  set details(String? details) => _$this._details = details;

  PrivacyRequestCreateRequestBuilder() {
    PrivacyRequestCreateRequest._defaults(this);
  }

  PrivacyRequestCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _subjectName = $v.subjectName;
      _subjectPhone = $v.subjectPhone;
      _subjectEmail = $v.subjectEmail;
      _details = $v.details;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyRequestCreateRequest other) {
    _$v = other as _$PrivacyRequestCreateRequest;
  }

  @override
  void update(void Function(PrivacyRequestCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyRequestCreateRequest build() => _build();

  _$PrivacyRequestCreateRequest _build() {
    final _$result =
        _$v ??
        _$PrivacyRequestCreateRequest._(
          type: BuiltValueNullFieldError.checkNotNull(
            type,
            r'PrivacyRequestCreateRequest',
            'type',
          ),
          subjectName: BuiltValueNullFieldError.checkNotNull(
            subjectName,
            r'PrivacyRequestCreateRequest',
            'subjectName',
          ),
          subjectPhone: subjectPhone,
          subjectEmail: subjectEmail,
          details: details,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
