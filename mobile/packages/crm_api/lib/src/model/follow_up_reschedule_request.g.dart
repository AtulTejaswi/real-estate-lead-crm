// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_reschedule_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpRescheduleRequest extends FollowUpRescheduleRequest {
  @override
  final DateTime dueAt;
  @override
  final String? reason;
  @override
  final bool? confirmPastDue;

  factory _$FollowUpRescheduleRequest([
    void Function(FollowUpRescheduleRequestBuilder)? updates,
  ]) => (FollowUpRescheduleRequestBuilder()..update(updates))._build();

  _$FollowUpRescheduleRequest._({
    required this.dueAt,
    this.reason,
    this.confirmPastDue,
  }) : super._();
  @override
  FollowUpRescheduleRequest rebuild(
    void Function(FollowUpRescheduleRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  FollowUpRescheduleRequestBuilder toBuilder() =>
      FollowUpRescheduleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpRescheduleRequest &&
        dueAt == other.dueAt &&
        reason == other.reason &&
        confirmPastDue == other.confirmPastDue;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, dueAt.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, confirmPastDue.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpRescheduleRequest')
          ..add('dueAt', dueAt)
          ..add('reason', reason)
          ..add('confirmPastDue', confirmPastDue))
        .toString();
  }
}

class FollowUpRescheduleRequestBuilder
    implements
        Builder<FollowUpRescheduleRequest, FollowUpRescheduleRequestBuilder> {
  _$FollowUpRescheduleRequest? _$v;

  DateTime? _dueAt;
  DateTime? get dueAt => _$this._dueAt;
  set dueAt(DateTime? dueAt) => _$this._dueAt = dueAt;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  bool? _confirmPastDue;
  bool? get confirmPastDue => _$this._confirmPastDue;
  set confirmPastDue(bool? confirmPastDue) =>
      _$this._confirmPastDue = confirmPastDue;

  FollowUpRescheduleRequestBuilder() {
    FollowUpRescheduleRequest._defaults(this);
  }

  FollowUpRescheduleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _dueAt = $v.dueAt;
      _reason = $v.reason;
      _confirmPastDue = $v.confirmPastDue;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpRescheduleRequest other) {
    _$v = other as _$FollowUpRescheduleRequest;
  }

  @override
  void update(void Function(FollowUpRescheduleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpRescheduleRequest build() => _build();

  _$FollowUpRescheduleRequest _build() {
    final _$result =
        _$v ??
        _$FollowUpRescheduleRequest._(
          dueAt: BuiltValueNullFieldError.checkNotNull(
            dueAt,
            r'FollowUpRescheduleRequest',
            'dueAt',
          ),
          reason: reason,
          confirmPastDue: confirmPastDue,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
