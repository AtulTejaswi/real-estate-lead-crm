// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_complete_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpCompleteResponse extends FollowUpCompleteResponse {
  @override
  final FollowUpResponse task;
  @override
  final FollowUpResponse? nextTask;

  factory _$FollowUpCompleteResponse([
    void Function(FollowUpCompleteResponseBuilder)? updates,
  ]) => (FollowUpCompleteResponseBuilder()..update(updates))._build();

  _$FollowUpCompleteResponse._({required this.task, this.nextTask}) : super._();
  @override
  FollowUpCompleteResponse rebuild(
    void Function(FollowUpCompleteResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  FollowUpCompleteResponseBuilder toBuilder() =>
      FollowUpCompleteResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpCompleteResponse &&
        task == other.task &&
        nextTask == other.nextTask;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, task.hashCode);
    _$hash = $jc(_$hash, nextTask.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpCompleteResponse')
          ..add('task', task)
          ..add('nextTask', nextTask))
        .toString();
  }
}

class FollowUpCompleteResponseBuilder
    implements
        Builder<FollowUpCompleteResponse, FollowUpCompleteResponseBuilder> {
  _$FollowUpCompleteResponse? _$v;

  FollowUpResponseBuilder? _task;
  FollowUpResponseBuilder get task =>
      _$this._task ??= FollowUpResponseBuilder();
  set task(FollowUpResponseBuilder? task) => _$this._task = task;

  FollowUpResponseBuilder? _nextTask;
  FollowUpResponseBuilder get nextTask =>
      _$this._nextTask ??= FollowUpResponseBuilder();
  set nextTask(FollowUpResponseBuilder? nextTask) =>
      _$this._nextTask = nextTask;

  FollowUpCompleteResponseBuilder() {
    FollowUpCompleteResponse._defaults(this);
  }

  FollowUpCompleteResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _task = $v.task.toBuilder();
      _nextTask = $v.nextTask?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpCompleteResponse other) {
    _$v = other as _$FollowUpCompleteResponse;
  }

  @override
  void update(void Function(FollowUpCompleteResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpCompleteResponse build() => _build();

  _$FollowUpCompleteResponse _build() {
    _$FollowUpCompleteResponse _$result;
    try {
      _$result =
          _$v ??
          _$FollowUpCompleteResponse._(
            task: task.build(),
            nextTask: _nextTask?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'task';
        task.build();
        _$failedField = 'nextTask';
        _nextTask?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'FollowUpCompleteResponse',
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
