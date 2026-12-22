// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_next_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduleNextRequest extends ScheduleNextRequest {
  @override
  final TaskType type;
  @override
  final DateTime dueAt;
  @override
  final String? notes;

  factory _$ScheduleNextRequest([
    void Function(ScheduleNextRequestBuilder)? updates,
  ]) => (ScheduleNextRequestBuilder()..update(updates))._build();

  _$ScheduleNextRequest._({required this.type, required this.dueAt, this.notes})
    : super._();
  @override
  ScheduleNextRequest rebuild(
    void Function(ScheduleNextRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ScheduleNextRequestBuilder toBuilder() =>
      ScheduleNextRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduleNextRequest &&
        type == other.type &&
        dueAt == other.dueAt &&
        notes == other.notes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, dueAt.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduleNextRequest')
          ..add('type', type)
          ..add('dueAt', dueAt)
          ..add('notes', notes))
        .toString();
  }
}

class ScheduleNextRequestBuilder
    implements Builder<ScheduleNextRequest, ScheduleNextRequestBuilder> {
  _$ScheduleNextRequest? _$v;

  TaskType? _type;
  TaskType? get type => _$this._type;
  set type(TaskType? type) => _$this._type = type;

  DateTime? _dueAt;
  DateTime? get dueAt => _$this._dueAt;
  set dueAt(DateTime? dueAt) => _$this._dueAt = dueAt;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  ScheduleNextRequestBuilder() {
    ScheduleNextRequest._defaults(this);
  }

  ScheduleNextRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _dueAt = $v.dueAt;
      _notes = $v.notes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduleNextRequest other) {
    _$v = other as _$ScheduleNextRequest;
  }

  @override
  void update(void Function(ScheduleNextRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduleNextRequest build() => _build();

  _$ScheduleNextRequest _build() {
    final _$result =
        _$v ??
        _$ScheduleNextRequest._(
          type: BuiltValueNullFieldError.checkNotNull(
            type,
            r'ScheduleNextRequest',
            'type',
          ),
          dueAt: BuiltValueNullFieldError.checkNotNull(
            dueAt,
            r'ScheduleNextRequest',
            'dueAt',
          ),
          notes: notes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
