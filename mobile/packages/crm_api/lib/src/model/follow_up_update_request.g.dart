// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpUpdateRequest extends FollowUpUpdateRequest {
  @override
  final TaskType? type;
  @override
  final String? notes;
  @override
  final String? assigneeId;

  factory _$FollowUpUpdateRequest([
    void Function(FollowUpUpdateRequestBuilder)? updates,
  ]) => (FollowUpUpdateRequestBuilder()..update(updates))._build();

  _$FollowUpUpdateRequest._({this.type, this.notes, this.assigneeId})
    : super._();
  @override
  FollowUpUpdateRequest rebuild(
    void Function(FollowUpUpdateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  FollowUpUpdateRequestBuilder toBuilder() =>
      FollowUpUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpUpdateRequest &&
        type == other.type &&
        notes == other.notes &&
        assigneeId == other.assigneeId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, assigneeId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpUpdateRequest')
          ..add('type', type)
          ..add('notes', notes)
          ..add('assigneeId', assigneeId))
        .toString();
  }
}

class FollowUpUpdateRequestBuilder
    implements Builder<FollowUpUpdateRequest, FollowUpUpdateRequestBuilder> {
  _$FollowUpUpdateRequest? _$v;

  TaskType? _type;
  TaskType? get type => _$this._type;
  set type(TaskType? type) => _$this._type = type;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  String? _assigneeId;
  String? get assigneeId => _$this._assigneeId;
  set assigneeId(String? assigneeId) => _$this._assigneeId = assigneeId;

  FollowUpUpdateRequestBuilder() {
    FollowUpUpdateRequest._defaults(this);
  }

  FollowUpUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _notes = $v.notes;
      _assigneeId = $v.assigneeId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpUpdateRequest other) {
    _$v = other as _$FollowUpUpdateRequest;
  }

  @override
  void update(void Function(FollowUpUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpUpdateRequest build() => _build();

  _$FollowUpUpdateRequest _build() {
    final _$result =
        _$v ??
        _$FollowUpUpdateRequest._(
          type: type,
          notes: notes,
          assigneeId: assigneeId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
