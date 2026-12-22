// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_cancel_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpCancelRequest extends FollowUpCancelRequest {
  @override
  final String reason;

  factory _$FollowUpCancelRequest([
    void Function(FollowUpCancelRequestBuilder)? updates,
  ]) => (FollowUpCancelRequestBuilder()..update(updates))._build();

  _$FollowUpCancelRequest._({required this.reason}) : super._();
  @override
  FollowUpCancelRequest rebuild(
    void Function(FollowUpCancelRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  FollowUpCancelRequestBuilder toBuilder() =>
      FollowUpCancelRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpCancelRequest && reason == other.reason;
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
      r'FollowUpCancelRequest',
    )..add('reason', reason)).toString();
  }
}

class FollowUpCancelRequestBuilder
    implements Builder<FollowUpCancelRequest, FollowUpCancelRequestBuilder> {
  _$FollowUpCancelRequest? _$v;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  FollowUpCancelRequestBuilder() {
    FollowUpCancelRequest._defaults(this);
  }

  FollowUpCancelRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpCancelRequest other) {
    _$v = other as _$FollowUpCancelRequest;
  }

  @override
  void update(void Function(FollowUpCancelRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpCancelRequest build() => _build();

  _$FollowUpCancelRequest _build() {
    final _$result =
        _$v ??
        _$FollowUpCancelRequest._(
          reason: BuiltValueNullFieldError.checkNotNull(
            reason,
            r'FollowUpCancelRequest',
            'reason',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
