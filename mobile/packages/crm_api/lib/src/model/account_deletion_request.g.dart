// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_deletion_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountDeletionRequest extends AccountDeletionRequest {
  @override
  final String? reason;

  factory _$AccountDeletionRequest([
    void Function(AccountDeletionRequestBuilder)? updates,
  ]) => (AccountDeletionRequestBuilder()..update(updates))._build();

  _$AccountDeletionRequest._({this.reason}) : super._();
  @override
  AccountDeletionRequest rebuild(
    void Function(AccountDeletionRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AccountDeletionRequestBuilder toBuilder() =>
      AccountDeletionRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountDeletionRequest && reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'AccountDeletionRequest',
    )..add('reason', reason)).toString();
  }
}

class AccountDeletionRequestBuilder
    implements Builder<AccountDeletionRequest, AccountDeletionRequestBuilder> {
  _$AccountDeletionRequest? _$v;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  AccountDeletionRequestBuilder() {
    AccountDeletionRequest._defaults(this);
  }

  AccountDeletionRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountDeletionRequest other) {
    _$v = other as _$AccountDeletionRequest;
  }

  @override
  void update(void Function(AccountDeletionRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountDeletionRequest build() => _build();

  _$AccountDeletionRequest _build() {
    final _$result = _$v ?? _$AccountDeletionRequest._(reason: reason);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
