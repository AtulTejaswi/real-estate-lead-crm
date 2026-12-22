// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duplicate_check_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DuplicateCheckRequest extends DuplicateCheckRequest {
  @override
  final String? phone;
  @override
  final String? email;
  @override
  final String? excludeLeadId;

  factory _$DuplicateCheckRequest([
    void Function(DuplicateCheckRequestBuilder)? updates,
  ]) => (DuplicateCheckRequestBuilder()..update(updates))._build();

  _$DuplicateCheckRequest._({this.phone, this.email, this.excludeLeadId})
    : super._();
  @override
  DuplicateCheckRequest rebuild(
    void Function(DuplicateCheckRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  DuplicateCheckRequestBuilder toBuilder() =>
      DuplicateCheckRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DuplicateCheckRequest &&
        phone == other.phone &&
        email == other.email &&
        excludeLeadId == other.excludeLeadId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, excludeLeadId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DuplicateCheckRequest')
          ..add('phone', phone)
          ..add('email', email)
          ..add('excludeLeadId', excludeLeadId))
        .toString();
  }
}

class DuplicateCheckRequestBuilder
    implements Builder<DuplicateCheckRequest, DuplicateCheckRequestBuilder> {
  _$DuplicateCheckRequest? _$v;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _excludeLeadId;
  String? get excludeLeadId => _$this._excludeLeadId;
  set excludeLeadId(String? excludeLeadId) =>
      _$this._excludeLeadId = excludeLeadId;

  DuplicateCheckRequestBuilder() {
    DuplicateCheckRequest._defaults(this);
  }

  DuplicateCheckRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _phone = $v.phone;
      _email = $v.email;
      _excludeLeadId = $v.excludeLeadId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DuplicateCheckRequest other) {
    _$v = other as _$DuplicateCheckRequest;
  }

  @override
  void update(void Function(DuplicateCheckRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DuplicateCheckRequest build() => _build();

  _$DuplicateCheckRequest _build() {
    final _$result =
        _$v ??
        _$DuplicateCheckRequest._(
          phone: phone,
          email: email,
          excludeLeadId: excludeLeadId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
