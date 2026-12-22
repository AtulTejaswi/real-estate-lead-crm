// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadCreateRequest extends LeadCreateRequest {
  @override
  final String name;
  @override
  final String phone;
  @override
  final String? alternatePhone;
  @override
  final String? email;
  @override
  final String? location;
  @override
  final String? propertyTypeId;
  @override
  final num? budgetMin;
  @override
  final num? budgetMax;
  @override
  final LeadPriority? priority;
  @override
  final String? notes;
  @override
  final String? requirementBhk;
  @override
  final num? requirementArea;
  @override
  final LeadPurpose? purpose;
  @override
  final String? possessionTimeline;
  @override
  final BuiltList<String>? tagIds;
  @override
  final ConsentStatus? consentStatus;
  @override
  final bool? doNotContact;
  @override
  final String sourceId;
  @override
  final String? stageId;
  @override
  final String? assignedUserId;

  factory _$LeadCreateRequest([
    void Function(LeadCreateRequestBuilder)? updates,
  ]) => (LeadCreateRequestBuilder()..update(updates))._build();

  _$LeadCreateRequest._({
    required this.name,
    required this.phone,
    this.alternatePhone,
    this.email,
    this.location,
    this.propertyTypeId,
    this.budgetMin,
    this.budgetMax,
    this.priority,
    this.notes,
    this.requirementBhk,
    this.requirementArea,
    this.purpose,
    this.possessionTimeline,
    this.tagIds,
    this.consentStatus,
    this.doNotContact,
    required this.sourceId,
    this.stageId,
    this.assignedUserId,
  }) : super._();
  @override
  LeadCreateRequest rebuild(void Function(LeadCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LeadCreateRequestBuilder toBuilder() =>
      LeadCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadCreateRequest &&
        name == other.name &&
        phone == other.phone &&
        alternatePhone == other.alternatePhone &&
        email == other.email &&
        location == other.location &&
        propertyTypeId == other.propertyTypeId &&
        budgetMin == other.budgetMin &&
        budgetMax == other.budgetMax &&
        priority == other.priority &&
        notes == other.notes &&
        requirementBhk == other.requirementBhk &&
        requirementArea == other.requirementArea &&
        purpose == other.purpose &&
        possessionTimeline == other.possessionTimeline &&
        tagIds == other.tagIds &&
        consentStatus == other.consentStatus &&
        doNotContact == other.doNotContact &&
        sourceId == other.sourceId &&
        stageId == other.stageId &&
        assignedUserId == other.assignedUserId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, alternatePhone.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, propertyTypeId.hashCode);
    _$hash = $jc(_$hash, budgetMin.hashCode);
    _$hash = $jc(_$hash, budgetMax.hashCode);
    _$hash = $jc(_$hash, priority.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, requirementBhk.hashCode);
    _$hash = $jc(_$hash, requirementArea.hashCode);
    _$hash = $jc(_$hash, purpose.hashCode);
    _$hash = $jc(_$hash, possessionTimeline.hashCode);
    _$hash = $jc(_$hash, tagIds.hashCode);
    _$hash = $jc(_$hash, consentStatus.hashCode);
    _$hash = $jc(_$hash, doNotContact.hashCode);
    _$hash = $jc(_$hash, sourceId.hashCode);
    _$hash = $jc(_$hash, stageId.hashCode);
    _$hash = $jc(_$hash, assignedUserId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LeadCreateRequest')
          ..add('name', name)
          ..add('phone', phone)
          ..add('alternatePhone', alternatePhone)
          ..add('email', email)
          ..add('location', location)
          ..add('propertyTypeId', propertyTypeId)
          ..add('budgetMin', budgetMin)
          ..add('budgetMax', budgetMax)
          ..add('priority', priority)
          ..add('notes', notes)
          ..add('requirementBhk', requirementBhk)
          ..add('requirementArea', requirementArea)
          ..add('purpose', purpose)
          ..add('possessionTimeline', possessionTimeline)
          ..add('tagIds', tagIds)
          ..add('consentStatus', consentStatus)
          ..add('doNotContact', doNotContact)
          ..add('sourceId', sourceId)
          ..add('stageId', stageId)
          ..add('assignedUserId', assignedUserId))
        .toString();
  }
}

class LeadCreateRequestBuilder
    implements Builder<LeadCreateRequest, LeadCreateRequestBuilder> {
  _$LeadCreateRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _alternatePhone;
  String? get alternatePhone => _$this._alternatePhone;
  set alternatePhone(String? alternatePhone) =>
      _$this._alternatePhone = alternatePhone;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _location;
  String? get location => _$this._location;
  set location(String? location) => _$this._location = location;

  String? _propertyTypeId;
  String? get propertyTypeId => _$this._propertyTypeId;
  set propertyTypeId(String? propertyTypeId) =>
      _$this._propertyTypeId = propertyTypeId;

  num? _budgetMin;
  num? get budgetMin => _$this._budgetMin;
  set budgetMin(num? budgetMin) => _$this._budgetMin = budgetMin;

  num? _budgetMax;
  num? get budgetMax => _$this._budgetMax;
  set budgetMax(num? budgetMax) => _$this._budgetMax = budgetMax;

  LeadPriority? _priority;
  LeadPriority? get priority => _$this._priority;
  set priority(LeadPriority? priority) => _$this._priority = priority;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  String? _requirementBhk;
  String? get requirementBhk => _$this._requirementBhk;
  set requirementBhk(String? requirementBhk) =>
      _$this._requirementBhk = requirementBhk;

  num? _requirementArea;
  num? get requirementArea => _$this._requirementArea;
  set requirementArea(num? requirementArea) =>
      _$this._requirementArea = requirementArea;

  LeadPurpose? _purpose;
  LeadPurpose? get purpose => _$this._purpose;
  set purpose(LeadPurpose? purpose) => _$this._purpose = purpose;

  String? _possessionTimeline;
  String? get possessionTimeline => _$this._possessionTimeline;
  set possessionTimeline(String? possessionTimeline) =>
      _$this._possessionTimeline = possessionTimeline;

  ListBuilder<String>? _tagIds;
  ListBuilder<String> get tagIds => _$this._tagIds ??= ListBuilder<String>();
  set tagIds(ListBuilder<String>? tagIds) => _$this._tagIds = tagIds;

  ConsentStatus? _consentStatus;
  ConsentStatus? get consentStatus => _$this._consentStatus;
  set consentStatus(ConsentStatus? consentStatus) =>
      _$this._consentStatus = consentStatus;

  bool? _doNotContact;
  bool? get doNotContact => _$this._doNotContact;
  set doNotContact(bool? doNotContact) => _$this._doNotContact = doNotContact;

  String? _sourceId;
  String? get sourceId => _$this._sourceId;
  set sourceId(String? sourceId) => _$this._sourceId = sourceId;

  String? _stageId;
  String? get stageId => _$this._stageId;
  set stageId(String? stageId) => _$this._stageId = stageId;

  String? _assignedUserId;
  String? get assignedUserId => _$this._assignedUserId;
  set assignedUserId(String? assignedUserId) =>
      _$this._assignedUserId = assignedUserId;

  LeadCreateRequestBuilder() {
    LeadCreateRequest._defaults(this);
  }

  LeadCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _phone = $v.phone;
      _alternatePhone = $v.alternatePhone;
      _email = $v.email;
      _location = $v.location;
      _propertyTypeId = $v.propertyTypeId;
      _budgetMin = $v.budgetMin;
      _budgetMax = $v.budgetMax;
      _priority = $v.priority;
      _notes = $v.notes;
      _requirementBhk = $v.requirementBhk;
      _requirementArea = $v.requirementArea;
      _purpose = $v.purpose;
      _possessionTimeline = $v.possessionTimeline;
      _tagIds = $v.tagIds?.toBuilder();
      _consentStatus = $v.consentStatus;
      _doNotContact = $v.doNotContact;
      _sourceId = $v.sourceId;
      _stageId = $v.stageId;
      _assignedUserId = $v.assignedUserId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadCreateRequest other) {
    _$v = other as _$LeadCreateRequest;
  }

  @override
  void update(void Function(LeadCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadCreateRequest build() => _build();

  _$LeadCreateRequest _build() {
    _$LeadCreateRequest _$result;
    try {
      _$result =
          _$v ??
          _$LeadCreateRequest._(
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'LeadCreateRequest',
              'name',
            ),
            phone: BuiltValueNullFieldError.checkNotNull(
              phone,
              r'LeadCreateRequest',
              'phone',
            ),
            alternatePhone: alternatePhone,
            email: email,
            location: location,
            propertyTypeId: propertyTypeId,
            budgetMin: budgetMin,
            budgetMax: budgetMax,
            priority: priority,
            notes: notes,
            requirementBhk: requirementBhk,
            requirementArea: requirementArea,
            purpose: purpose,
            possessionTimeline: possessionTimeline,
            tagIds: _tagIds?.build(),
            consentStatus: consentStatus,
            doNotContact: doNotContact,
            sourceId: BuiltValueNullFieldError.checkNotNull(
              sourceId,
              r'LeadCreateRequest',
              'sourceId',
            ),
            stageId: stageId,
            assignedUserId: assignedUserId,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tagIds';
        _tagIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'LeadCreateRequest',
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
