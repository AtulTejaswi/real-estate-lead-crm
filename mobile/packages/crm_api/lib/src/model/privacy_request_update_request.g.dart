// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_request_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyRequestUpdateRequest extends PrivacyRequestUpdateRequest {
  @override
  final PrivacyRequestStatus? status;
  @override
  final String? outcome;

  factory _$PrivacyRequestUpdateRequest([
    void Function(PrivacyRequestUpdateRequestBuilder)? updates,
  ]) => (PrivacyRequestUpdateRequestBuilder()..update(updates))._build();

  _$PrivacyRequestUpdateRequest._({this.status, this.outcome}) : super._();
  @override
  PrivacyRequestUpdateRequest rebuild(
    void Function(PrivacyRequestUpdateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  PrivacyRequestUpdateRequestBuilder toBuilder() =>
      PrivacyRequestUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyRequestUpdateRequest &&
        status == other.status &&
        outcome == other.outcome;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyRequestUpdateRequest')
          ..add('status', status)
          ..add('outcome', outcome))
        .toString();
  }
}

class PrivacyRequestUpdateRequestBuilder
    implements
        Builder<
          PrivacyRequestUpdateRequest,
          PrivacyRequestUpdateRequestBuilder
        > {
  _$PrivacyRequestUpdateRequest? _$v;

  PrivacyRequestStatus? _status;
  PrivacyRequestStatus? get status => _$this._status;
  set status(PrivacyRequestStatus? status) => _$this._status = status;

  String? _outcome;
  String? get outcome => _$this._outcome;
  set outcome(String? outcome) => _$this._outcome = outcome;

  PrivacyRequestUpdateRequestBuilder() {
    PrivacyRequestUpdateRequest._defaults(this);
  }

  PrivacyRequestUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _outcome = $v.outcome;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyRequestUpdateRequest other) {
    _$v = other as _$PrivacyRequestUpdateRequest;
  }

  @override
  void update(void Function(PrivacyRequestUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyRequestUpdateRequest build() => _build();

  _$PrivacyRequestUpdateRequest _build() {
    final _$result =
        _$v ??
        _$PrivacyRequestUpdateRequest._(status: status, outcome: outcome);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
