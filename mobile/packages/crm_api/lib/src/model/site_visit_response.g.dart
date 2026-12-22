// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_visit_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SiteVisitResponse extends SiteVisitResponse {
  @override
  final String id;
  @override
  final LeadRef lead;
  @override
  final SiteVisitResponseProperty? property;
  @override
  final UserRef agent;
  @override
  final DateTime scheduledAt;
  @override
  final String location;
  @override
  final VisitStatus status;
  @override
  final String? notes;
  @override
  final String? feedback;
  @override
  final DateTime? outcomeAt;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$SiteVisitResponse([
    void Function(SiteVisitResponseBuilder)? updates,
  ]) => (SiteVisitResponseBuilder()..update(updates))._build();

  _$SiteVisitResponse._({
    required this.id,
    required this.lead,
    this.property,
    required this.agent,
    required this.scheduledAt,
    required this.location,
    required this.status,
    this.notes,
    this.feedback,
    this.outcomeAt,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  SiteVisitResponse rebuild(void Function(SiteVisitResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SiteVisitResponseBuilder toBuilder() =>
      SiteVisitResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SiteVisitResponse &&
        id == other.id &&
        lead == other.lead &&
        property == other.property &&
        agent == other.agent &&
        scheduledAt == other.scheduledAt &&
        location == other.location &&
        status == other.status &&
        notes == other.notes &&
        feedback == other.feedback &&
        outcomeAt == other.outcomeAt &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, lead.hashCode);
    _$hash = $jc(_$hash, property.hashCode);
    _$hash = $jc(_$hash, agent.hashCode);
    _$hash = $jc(_$hash, scheduledAt.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, feedback.hashCode);
    _$hash = $jc(_$hash, outcomeAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SiteVisitResponse')
          ..add('id', id)
          ..add('lead', lead)
          ..add('property', property)
          ..add('agent', agent)
          ..add('scheduledAt', scheduledAt)
          ..add('location', location)
          ..add('status', status)
          ..add('notes', notes)
          ..add('feedback', feedback)
          ..add('outcomeAt', outcomeAt)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class SiteVisitResponseBuilder
    implements Builder<SiteVisitResponse, SiteVisitResponseBuilder> {
  _$SiteVisitResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  LeadRefBuilder? _lead;
  LeadRefBuilder get lead => _$this._lead ??= LeadRefBuilder();
  set lead(LeadRefBuilder? lead) => _$this._lead = lead;

  SiteVisitResponsePropertyBuilder? _property;
  SiteVisitResponsePropertyBuilder get property =>
      _$this._property ??= SiteVisitResponsePropertyBuilder();
  set property(SiteVisitResponsePropertyBuilder? property) =>
      _$this._property = property;

  UserRefBuilder? _agent;
  UserRefBuilder get agent => _$this._agent ??= UserRefBuilder();
  set agent(UserRefBuilder? agent) => _$this._agent = agent;

  DateTime? _scheduledAt;
  DateTime? get scheduledAt => _$this._scheduledAt;
  set scheduledAt(DateTime? scheduledAt) => _$this._scheduledAt = scheduledAt;

  String? _location;
  String? get location => _$this._location;
  set location(String? location) => _$this._location = location;

  VisitStatus? _status;
  VisitStatus? get status => _$this._status;
  set status(VisitStatus? status) => _$this._status = status;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  String? _feedback;
  String? get feedback => _$this._feedback;
  set feedback(String? feedback) => _$this._feedback = feedback;

  DateTime? _outcomeAt;
  DateTime? get outcomeAt => _$this._outcomeAt;
  set outcomeAt(DateTime? outcomeAt) => _$this._outcomeAt = outcomeAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  SiteVisitResponseBuilder() {
    SiteVisitResponse._defaults(this);
  }

  SiteVisitResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _lead = $v.lead.toBuilder();
      _property = $v.property?.toBuilder();
      _agent = $v.agent.toBuilder();
      _scheduledAt = $v.scheduledAt;
      _location = $v.location;
      _status = $v.status;
      _notes = $v.notes;
      _feedback = $v.feedback;
      _outcomeAt = $v.outcomeAt;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SiteVisitResponse other) {
    _$v = other as _$SiteVisitResponse;
  }

  @override
  void update(void Function(SiteVisitResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SiteVisitResponse build() => _build();

  _$SiteVisitResponse _build() {
    _$SiteVisitResponse _$result;
    try {
      _$result =
          _$v ??
          _$SiteVisitResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'SiteVisitResponse',
              'id',
            ),
            lead: lead.build(),
            property: _property?.build(),
            agent: agent.build(),
            scheduledAt: BuiltValueNullFieldError.checkNotNull(
              scheduledAt,
              r'SiteVisitResponse',
              'scheduledAt',
            ),
            location: BuiltValueNullFieldError.checkNotNull(
              location,
              r'SiteVisitResponse',
              'location',
            ),
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'SiteVisitResponse',
              'status',
            ),
            notes: notes,
            feedback: feedback,
            outcomeAt: outcomeAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'SiteVisitResponse',
              'createdAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'SiteVisitResponse',
              'updatedAt',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'SiteVisitResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'lead';
        lead.build();
        _$failedField = 'property';
        _property?.build();
        _$failedField = 'agent';
        agent.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SiteVisitResponse',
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
