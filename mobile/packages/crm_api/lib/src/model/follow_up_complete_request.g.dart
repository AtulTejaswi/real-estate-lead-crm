// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_complete_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpCompleteRequest extends FollowUpCompleteRequest {
  @override
  final String outcome;
  @override
  final String? note;
  @override
  final ScheduleNextRequest? scheduleNext;

  factory _$FollowUpCompleteRequest([
    void Function(FollowUpCompleteRequestBuilder)? updates,
  ]) => (FollowUpCompleteRequestBuilder()..update(updates))._build();

  _$FollowUpCompleteRequest._({
    required this.outcome,
    this.note,
    this.scheduleNext,
  }) : super._();
  @override
  FollowUpCompleteRequest rebuild(
    void Function(FollowUpCompleteRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  FollowUpCompleteRequestBuilder toBuilder() =>
      FollowUpCompleteRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpCompleteRequest &&
        outcome == other.outcome &&
        note == other.note &&
        scheduleNext == other.scheduleNext;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, scheduleNext.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpCompleteRequest')
          ..add('outcome', outcome)
          ..add('note', note)
          ..add('scheduleNext', scheduleNext))
        .toString();
  }
}

class FollowUpCompleteRequestBuilder
    implements
        Builder<FollowUpCompleteRequest, FollowUpCompleteRequestBuilder> {
  _$FollowUpCompleteRequest? _$v;

  String? _outcome;
  String? get outcome => _$this._outcome;
  set outcome(String? outcome) => _$this._outcome = outcome;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ScheduleNextRequestBuilder? _scheduleNext;
  ScheduleNextRequestBuilder get scheduleNext =>
      _$this._scheduleNext ??= ScheduleNextRequestBuilder();
  set scheduleNext(ScheduleNextRequestBuilder? scheduleNext) =>
      _$this._scheduleNext = scheduleNext;

  FollowUpCompleteRequestBuilder() {
    FollowUpCompleteRequest._defaults(this);
  }

  FollowUpCompleteRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _outcome = $v.outcome;
      _note = $v.note;
      _scheduleNext = $v.scheduleNext?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpCompleteRequest other) {
    _$v = other as _$FollowUpCompleteRequest;
  }

  @override
  void update(void Function(FollowUpCompleteRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpCompleteRequest build() => _build();

  _$FollowUpCompleteRequest _build() {
    _$FollowUpCompleteRequest _$result;
    try {
      _$result =
          _$v ??
          _$FollowUpCompleteRequest._(
            outcome: BuiltValueNullFieldError.checkNotNull(
              outcome,
              r'FollowUpCompleteRequest',
              'outcome',
            ),
            note: note,
            scheduleNext: _scheduleNext?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'scheduleNext';
        _scheduleNext?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'FollowUpCompleteRequest',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
