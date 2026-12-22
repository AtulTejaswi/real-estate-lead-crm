// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_verify_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MfaVerifyRequest extends MfaVerifyRequest {
  @override
  final String mfaToken;
  @override
  final String? code;
  @override
  final String? recoveryCode;

  factory _$MfaVerifyRequest([
    void Function(MfaVerifyRequestBuilder)? updates,
  ]) => (MfaVerifyRequestBuilder()..update(updates))._build();

  _$MfaVerifyRequest._({required this.mfaToken, this.code, this.recoveryCode})
    : super._();
  @override
  MfaVerifyRequest rebuild(void Function(MfaVerifyRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MfaVerifyRequestBuilder toBuilder() =>
      MfaVerifyRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MfaVerifyRequest &&
        mfaToken == other.mfaToken &&
        code == other.code &&
        recoveryCode == other.recoveryCode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mfaToken.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, recoveryCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MfaVerifyRequest')
          ..add('mfaToken', mfaToken)
          ..add('code', code)
          ..add('recoveryCode', recoveryCode))
        .toString();
  }
}

class MfaVerifyRequestBuilder
    implements Builder<MfaVerifyRequest, MfaVerifyRequestBuilder> {
  _$MfaVerifyRequest? _$v;

  String? _mfaToken;
  String? get mfaToken => _$this._mfaToken;
  set mfaToken(String? mfaToken) => _$this._mfaToken = mfaToken;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _recoveryCode;
  String? get recoveryCode => _$this._recoveryCode;
  set recoveryCode(String? recoveryCode) => _$this._recoveryCode = recoveryCode;

  MfaVerifyRequestBuilder() {
    MfaVerifyRequest._defaults(this);
  }

  MfaVerifyRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mfaToken = $v.mfaToken;
      _code = $v.code;
      _recoveryCode = $v.recoveryCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MfaVerifyRequest other) {
    _$v = other as _$MfaVerifyRequest;
  }

  @override
  void update(void Function(MfaVerifyRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MfaVerifyRequest build() => _build();

  _$MfaVerifyRequest _build() {
    final _$result =
        _$v ??
        _$MfaVerifyRequest._(
          mfaToken: BuiltValueNullFieldError.checkNotNull(
            mfaToken,
            r'MfaVerifyRequest',
            'mfaToken',
          ),
          code: code,
          recoveryCode: recoveryCode,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
