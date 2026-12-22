// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_password_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ForgotPasswordRequest extends ForgotPasswordRequest {
  @override
  final String organizationSlug;
  @override
  final String email;

  factory _$ForgotPasswordRequest([
    void Function(ForgotPasswordRequestBuilder)? updates,
  ]) => (ForgotPasswordRequestBuilder()..update(updates))._build();

  _$ForgotPasswordRequest._({
    required this.organizationSlug,
    required this.email,
  }) : super._();
  @override
  ForgotPasswordRequest rebuild(
    void Function(ForgotPasswordRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ForgotPasswordRequestBuilder toBuilder() =>
      ForgotPasswordRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ForgotPasswordRequest &&
        organizationSlug == other.organizationSlug &&
        email == other.email;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, organizationSlug.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ForgotPasswordRequest')
          ..add('organizationSlug', organizationSlug)
          ..add('email', email))
        .toString();
  }
}

class ForgotPasswordRequestBuilder
    implements Builder<ForgotPasswordRequest, ForgotPasswordRequestBuilder> {
  _$ForgotPasswordRequest? _$v;

  String? _organizationSlug;
  String? get organizationSlug => _$this._organizationSlug;
  set organizationSlug(String? organizationSlug) =>
      _$this._organizationSlug = organizationSlug;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  ForgotPasswordRequestBuilder() {
    ForgotPasswordRequest._defaults(this);
  }

  ForgotPasswordRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _organizationSlug = $v.organizationSlug;
      _email = $v.email;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ForgotPasswordRequest other) {
    _$v = other as _$ForgotPasswordRequest;
  }

  @override
  void update(void Function(ForgotPasswordRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ForgotPasswordRequest build() => _build();

  _$ForgotPasswordRequest _build() {
    final _$result =
        _$v ??
        _$ForgotPasswordRequest._(
          organizationSlug: BuiltValueNullFieldError.checkNotNull(
            organizationSlug,
            r'ForgotPasswordRequest',
            'organizationSlug',
          ),
          email: BuiltValueNullFieldError.checkNotNull(
            email,
            r'ForgotPasswordRequest',
            'email',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
