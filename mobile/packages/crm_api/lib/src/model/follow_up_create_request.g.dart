// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpCreateRequest extends FollowUpCreateRequest {
  @override
  final String leadId;
  @override
  final String? assigneeId;
  @override
  final TaskType type;
  @override
  final DateTime dueAt;
  @override
  final String? notes;
  @override
  final bool? confirmPastDue;

  factory _$FollowUpCreateRequest([
    void Function(FollowUpCreateRequestBuilder)? updates,
  ]) => (FollowUpCreateRequestBuilder()..update(updates))._build();

  _$FollowUpCreateRequest._({
    required this.leadId,
    this.assigneeId,
    required this.type,
    required this.dueAt,
    this.notes,
    this.confirmPastDue,
  }) : super._();
  @override
  FollowUpCreateRequest rebuild(
    void Function(FollowUpCreateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  FollowUpCreateRequestBuilder toBuilder() =>
      FollowUpCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpCreateRequest &&
        leadId == other.leadId &&
        assigneeId == other.assigneeId &&
        type == other.type &&
        dueAt == other.dueAt &&
        notes == other.notes &&
        confirmPastDue == other.confirmPastDue;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, leadId.hashCode);
    _$hash = $jc(_$hash, assigneeId.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, dueAt.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, confirmPastDue.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpCreateRequest')
          ..add('leadId', leadId)
          ..add('assigneeId', assigneeId)
          ..add('type', type)
          ..add('dueAt', dueAt)
          ..add('notes', notes)
          ..add('confirmPastDue', confirmPastDue))
        .toString();
  }
}

class FollowUpCreateRequestBuilder
    implements Builder<FollowUpCreateRequest, FollowUpCreateRequestBuilder> {
  _$FollowUpCreateRequest? _$v;

  String? _leadId;
  String? get leadId => _$this._leadId;
  set leadId(String? leadId) => _$this._leadId = leadId;

  String? _assigneeId;
  String? get assigneeId => _$this._assigneeId;
  set assigneeId(String? assigneeId) => _$this._assigneeId = assigneeId;

  TaskType? _type;
  TaskType? get type => _$this._type;
  set type(TaskType? type) => _$this._type = type;

  DateTime? _dueAt;
  DateTime? get dueAt => _$this._dueAt;
  set dueAt(DateTime? dueAt) => _$this._dueAt = dueAt;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  bool? _confirmPastDue;
  bool? get confirmPastDue => _$this._confirmPastDue;
  set confirmPastDue(bool? confirmPastDue) =>
      _$this._confirmPastDue = confirmPastDue;

  FollowUpCreateRequestBuilder() {
    FollowUpCreateRequest._defaults(this);
  }

  FollowUpCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _leadId = $v.leadId;
      _assigneeId = $v.assigneeId;
      _type = $v.type;
      _dueAt = $v.dueAt;
      _notes = $v.notes;
      _confirmPastDue = $v.confirmPastDue;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpCreateRequest other) {
    _$v = other as _$FollowUpCreateRequest;
  }

  @override
  void update(void Function(FollowUpCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpCreateRequest build() => _build();

  _$FollowUpCreateRequest _build() {
    final _$result =
        _$v ??
        _$FollowUpCreateRequest._(
          leadId: BuiltValueNullFieldError.checkNotNull(
            leadId,
            r'FollowUpCreateRequest',
            'leadId',
          ),
          assigneeId: assigneeId,
          type: BuiltValueNullFieldError.checkNotNull(
            type,
            r'FollowUpCreateRequest',
            'type',
          ),
          dueAt: BuiltValueNullFieldError.checkNotNull(
            dueAt,
            r'FollowUpCreateRequest',
            'dueAt',
          ),
          notes: notes,
          confirmPastDue: confirmPastDue,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
