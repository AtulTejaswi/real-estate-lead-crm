// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_visit_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SiteVisitUpdateRequest extends SiteVisitUpdateRequest {
  @override
  final String? propertyId;
  @override
  final String? agentId;
  @override
  final DateTime? scheduledAt;
  @override
  final String? location;
  @override
  final String? notes;
  @override
  final bool? confirmOverlap;

  factory _$SiteVisitUpdateRequest([
    void Function(SiteVisitUpdateRequestBuilder)? updates,
  ]) => (SiteVisitUpdateRequestBuilder()..update(updates))._build();

  _$SiteVisitUpdateRequest._({
    this.propertyId,
    this.agentId,
    this.scheduledAt,
    this.location,
    this.notes,
    this.confirmOverlap,
  }) : super._();
  @override
  SiteVisitUpdateRequest rebuild(
    void Function(SiteVisitUpdateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SiteVisitUpdateRequestBuilder toBuilder() =>
      SiteVisitUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SiteVisitUpdateRequest &&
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
    return (newBuiltValueToStringHelper(r'SiteVisitUpdateRequest')
          ..add('propertyId', propertyId)
          ..add('agentId', agentId)
          ..add('scheduledAt', scheduledAt)
          ..add('location', location)
          ..add('notes', notes)
          ..add('confirmOverlap', confirmOverlap))
        .toString();
  }
}

class SiteVisitUpdateRequestBuilder
    implements Builder<SiteVisitUpdateRequest, SiteVisitUpdateRequestBuilder> {
  _$SiteVisitUpdateRequest? _$v;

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

  SiteVisitUpdateRequestBuilder() {
    SiteVisitUpdateRequest._defaults(this);
  }

  SiteVisitUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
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
  void replace(SiteVisitUpdateRequest other) {
    _$v = other as _$SiteVisitUpdateRequest;
  }

  @override
  void update(void Function(SiteVisitUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SiteVisitUpdateRequest build() => _build();

  _$SiteVisitUpdateRequest _build() {
    final _$result =
        _$v ??
        _$SiteVisitUpdateRequest._(
          propertyId: propertyId,
          agentId: agentId,
          scheduledAt: scheduledAt,
          location: location,
          notes: notes,
          confirmOverlap: confirmOverlap,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
