// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpResponse extends FollowUpResponse {
  @override
  final String id;
  @override
  final LeadRef lead;
  @override
  final UserRef assignee;
  @override
  final TaskType type;
  @override
  final DateTime dueAt;
  @override
  final TaskStatus status;
  @override
  final String? notes;
  @override
  final String? outcome;
  @override
  final DateTime? completedAt;
  @override
  final UserRef? completedBy;
  @override
  final String? cancelledReason;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$FollowUpResponse([
    void Function(FollowUpResponseBuilder)? updates,
  ]) => (FollowUpResponseBuilder()..update(updates))._build();

  _$FollowUpResponse._({
    required this.id,
    required this.lead,
    required this.assignee,
    required this.type,
    required this.dueAt,
    required this.status,
    this.notes,
    this.outcome,
    this.completedAt,
    this.completedBy,
    this.cancelledReason,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  FollowUpResponse rebuild(void Function(FollowUpResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FollowUpResponseBuilder toBuilder() =>
      FollowUpResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpResponse &&
        id == other.id &&
        lead == other.lead &&
        assignee == other.assignee &&
        type == other.type &&
        dueAt == other.dueAt &&
        status == other.status &&
        notes == other.notes &&
        outcome == other.outcome &&
        completedAt == other.completedAt &&
        completedBy == other.completedBy &&
        cancelledReason == other.cancelledReason &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, lead.hashCode);
    _$hash = $jc(_$hash, assignee.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, dueAt.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, completedAt.hashCode);
    _$hash = $jc(_$hash, completedBy.hashCode);
    _$hash = $jc(_$hash, cancelledReason.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FollowUpResponse')
          ..add('id', id)
          ..add('lead', lead)
          ..add('assignee', assignee)
          ..add('type', type)
          ..add('dueAt', dueAt)
          ..add('status', status)
          ..add('notes', notes)
          ..add('outcome', outcome)
          ..add('completedAt', completedAt)
          ..add('completedBy', completedBy)
          ..add('cancelledReason', cancelledReason)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class FollowUpResponseBuilder
    implements Builder<FollowUpResponse, FollowUpResponseBuilder> {
  _$FollowUpResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  LeadRefBuilder? _lead;
  LeadRefBuilder get lead => _$this._lead ??= LeadRefBuilder();
  set lead(LeadRefBuilder? lead) => _$this._lead = lead;

  UserRefBuilder? _assignee;
  UserRefBuilder get assignee => _$this._assignee ??= UserRefBuilder();
  set assignee(UserRefBuilder? assignee) => _$this._assignee = assignee;

  TaskType? _type;
  TaskType? get type => _$this._type;
  set type(TaskType? type) => _$this._type = type;

  DateTime? _dueAt;
  DateTime? get dueAt => _$this._dueAt;
  set dueAt(DateTime? dueAt) => _$this._dueAt = dueAt;

  TaskStatus? _status;
  TaskStatus? get status => _$this._status;
  set status(TaskStatus? status) => _$this._status = status;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  String? _outcome;
  String? get outcome => _$this._outcome;
  set outcome(String? outcome) => _$this._outcome = outcome;

  DateTime? _completedAt;
  DateTime? get completedAt => _$this._completedAt;
  set completedAt(DateTime? completedAt) => _$this._completedAt = completedAt;

  UserRefBuilder? _completedBy;
  UserRefBuilder get completedBy => _$this._completedBy ??= UserRefBuilder();
  set completedBy(UserRefBuilder? completedBy) =>
      _$this._completedBy = completedBy;

  String? _cancelledReason;
  String? get cancelledReason => _$this._cancelledReason;
  set cancelledReason(String? cancelledReason) =>
      _$this._cancelledReason = cancelledReason;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  FollowUpResponseBuilder() {
    FollowUpResponse._defaults(this);
  }

  FollowUpResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _lead = $v.lead.toBuilder();
      _assignee = $v.assignee.toBuilder();
      _type = $v.type;
      _dueAt = $v.dueAt;
      _status = $v.status;
      _notes = $v.notes;
      _outcome = $v.outcome;
      _completedAt = $v.completedAt;
      _completedBy = $v.completedBy?.toBuilder();
      _cancelledReason = $v.cancelledReason;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpResponse other) {
    _$v = other as _$FollowUpResponse;
  }

  @override
  void update(void Function(FollowUpResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpResponse build() => _build();

  _$FollowUpResponse _build() {
    _$FollowUpResponse _$result;
    try {
      _$result =
          _$v ??
          _$FollowUpResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'FollowUpResponse',
              'id',
            ),
            lead: lead.build(),
            assignee: assignee.build(),
            type: BuiltValueNullFieldError.checkNotNull(
              type,
              r'FollowUpResponse',
              'type',
            ),
            dueAt: BuiltValueNullFieldError.checkNotNull(
              dueAt,
              r'FollowUpResponse',
              'dueAt',
            ),
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'FollowUpResponse',
              'status',
            ),
            notes: notes,
            outcome: outcome,
            completedAt: completedAt,
            completedBy: _completedBy?.build(),
            cancelledReason: cancelledReason,
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'FollowUpResponse',
              'createdAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'FollowUpResponse',
              'updatedAt',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'FollowUpResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'lead';
        lead.build();
        _$failedField = 'assignee';
        assignee.build();

        _$failedField = 'completedBy';
        _completedBy?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'FollowUpResponse',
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
