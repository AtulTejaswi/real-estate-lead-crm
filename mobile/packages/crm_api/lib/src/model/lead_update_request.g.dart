// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadUpdateRequest extends LeadUpdateRequest {
  @override
  final String? name;
  @override
  final String? phone;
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
  final String? sourceId;

  factory _$LeadUpdateRequest([
    void Function(LeadUpdateRequestBuilder)? updates,
  ]) => (LeadUpdateRequestBuilder()..update(updates))._build();

  _$LeadUpdateRequest._({
    this.name,
    this.phone,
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
    this.sourceId,
  }) : super._();
  @override
  LeadUpdateRequest rebuild(void Function(LeadUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LeadUpdateRequestBuilder toBuilder() =>
      LeadUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadUpdateRequest &&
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
        sourceId == other.sourceId;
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
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LeadUpdateRequest')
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
          ..add('sourceId', sourceId))
        .toString();
  }
}

class LeadUpdateRequestBuilder
    implements Builder<LeadUpdateRequest, LeadUpdateRequestBuilder> {
  _$LeadUpdateRequest? _$v;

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

  LeadUpdateRequestBuilder() {
    LeadUpdateRequest._defaults(this);
  }

  LeadUpdateRequestBuilder get _$this {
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
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadUpdateRequest other) {
    _$v = other as _$LeadUpdateRequest;
  }

  @override
  void update(void Function(LeadUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadUpdateRequest build() => _build();

  _$LeadUpdateRequest _build() {
    _$LeadUpdateRequest _$result;
    try {
      _$result =
          _$v ??
          _$LeadUpdateRequest._(
            name: name,
            phone: phone,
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
            sourceId: sourceId,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tagIds';
        _tagIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'LeadUpdateRequest',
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
