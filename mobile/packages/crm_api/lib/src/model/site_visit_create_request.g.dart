// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_visit_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SiteVisitCreateRequest extends SiteVisitCreateRequest {
  @override
  final String leadId;
  @override
  final String? propertyId;
  @override
  final String agentId;
  @override
  final DateTime scheduledAt;
  @override
  final String location;
  @override
  final String? notes;
  @override
  final bool? confirmOverlap;

  factory _$SiteVisitCreateRequest([
    void Function(SiteVisitCreateRequestBuilder)? updates,
  ]) => (SiteVisitCreateRequestBuilder()..update(updates))._build();

  _$SiteVisitCreateRequest._({
    required this.leadId,
    this.propertyId,
    required this.agentId,
    required this.scheduledAt,
    required this.location,
    this.notes,
    this.confirmOverlap,
  }) : super._();
  @override
  SiteVisitCreateRequest rebuild(
    void Function(SiteVisitCreateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SiteVisitCreateRequestBuilder toBuilder() =>
      SiteVisitCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SiteVisitCreateRequest &&
        leadId == other.leadId &&
        propertyId == other.propertyId &&
        agentId == other.agentId &&
        scheduledAt == other.scheduledAt &&
        location == other.location &&
        notes == other.notes &&
        confirmOverlap == other.confirmOverlap;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, leadId.hashCode);
    _$hash = $jc(_$hash, propertyId.hashCode);
    _$hash = $jc(_$hash, agentId.hashCode);
    _$hash = $jc(_$hash, scheduledAt.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, confirmOverlap.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SiteVisitCreateRequest')
          ..add('leadId', leadId)
          ..add('propertyId', propertyId)
          ..add('agentId', agentId)
          ..add('scheduledAt', scheduledAt)
          ..add('location', location)
          ..add('notes', notes)
          ..add('confirmOverlap', confirmOverlap))
        .toString();
  }
}

class SiteVisitCreateRequestBuilder
    implements Builder<SiteVisitCreateRequest, SiteVisitCreateRequestBuilder> {
  _$SiteVisitCreateRequest? _$v;

  String? _leadId;
  String? get leadId => _$this._leadId;
  set leadId(String? leadId) => _$this._leadId = leadId;

  String? _propertyId;
  String? get propertyId => _$this._propertyId;
  set propertyId(String? propertyId) => _$this._propertyId = propertyId;

  String? _agentId;
  String? get agentId => _$this._agentId;
  set agentId(String? agentId) => _$this._agentId = agentId;

  DateTime? _scheduledAt;
  DateTime? get scheduledAt => _$this._scheduledAt;
  set scheduledAt(DateTime? scheduledAt) => _$this._scheduledAt = scheduledAt;

  String? _location;
  String? get location => _$this._location;
  set location(String? location) => _$this._location = location;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  bool? _confirmOverlap;
  bool? get confirmOverlap => _$this._confirmOverlap;
  set confirmOverlap(bool? confirmOverlap) =>
      _$this._confirmOverlap = confirmOverlap;

  SiteVisitCreateRequestBuilder() {
    SiteVisitCreateRequest._defaults(this);
  }

  SiteVisitCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _leadId = $v.leadId;
      _propertyId = $v.propertyId;
      _agentId = $v.agentId;
      _scheduledAt = $v.scheduledAt;
      _location = $v.location;
      _notes = $v.notes;
      _confirmOverlap = $v.confirmOverlap;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SiteVisitCreateRequest other) {
    _$v = other as _$SiteVisitCreateRequest;
  }

  @override
  void update(void Function(SiteVisitCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SiteVisitCreateRequest build() => _build();

  _$SiteVisitCreateRequest _build() {
    final _$result =
        _$v ??
        _$SiteVisitCreateRequest._(
          leadId: BuiltValueNullFieldError.checkNotNull(
            leadId,
            r'SiteVisitCreateRequest',
            'leadId',
          ),
          propertyId: propertyId,
          agentId: BuiltValueNullFieldError.checkNotNull(
            agentId,
            r'SiteVisitCreateRequest',
            'agentId',
          ),
          scheduledAt: BuiltValueNullFieldError.checkNotNull(
            scheduledAt,
            r'SiteVisitCreateRequest',
            'scheduledAt',
          ),
          location: BuiltValueNullFieldError.checkNotNull(
            location,
            r'SiteVisitCreateRequest',
            'location',
          ),
          notes: notes,
          confirmOverlap: confirmOverlap,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
