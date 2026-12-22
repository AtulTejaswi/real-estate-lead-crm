// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadResponse extends LeadResponse {
  @override
  final String id;
  @override
  final String leadNumber;
  @override
  final String name;
  @override
  final String phone;
  @override
  final String? phoneRaw;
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
  final String? currency;
  @override
  final SourceRef? source_;
  @override
  final StageRef stage;
  @override
  final UserRef? assignedUser;
  @override
  final LeadPriority priority;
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
  final ConsentStatus consentStatus;
  @override
  final DateTime? consentRecordedAt;
  @override
  final bool doNotContact;
  @override
  final String? lostReasonId;
  @override
  final String? lostReasonNote;
  @override
  final DateTime? convertedAt;
  @override
  final DateTime? lostAt;
  @override
  final DateTime? nextFollowUpAt;
  @override
  final DateTime? archivedAt;
  @override
  final BuiltList<TagRef> tags;
  @override
  final BuiltList<String>? interestedPropertyIds;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$LeadResponse([void Function(LeadResponseBuilder)? updates]) =>
      (LeadResponseBuilder()..update(updates))._build();

  _$LeadResponse._({
    required this.id,
    required this.leadNumber,
    required this.name,
    required this.phone,
    this.phoneRaw,
    this.alternatePhone,
    this.email,
    this.location,
    this.propertyTypeId,
    this.budgetMin,
    this.budgetMax,
    this.currency,
    this.source_,
    required this.stage,
    this.assignedUser,
    required this.priority,
    this.notes,
    this.requirementBhk,
    this.requirementArea,
    this.purpose,
    this.possessionTimeline,
    required this.consentStatus,
    this.consentRecordedAt,
    required this.doNotContact,
    this.lostReasonId,
    this.lostReasonNote,
    this.convertedAt,
    this.lostAt,
    this.nextFollowUpAt,
    this.archivedAt,
    required this.tags,
    this.interestedPropertyIds,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  LeadResponse rebuild(void Function(LeadResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LeadResponseBuilder toBuilder() => LeadResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadResponse &&
        id == other.id &&
        leadNumber == other.leadNumber &&
        name == other.name &&
        phone == other.phone &&
        phoneRaw == other.phoneRaw &&
        alternatePhone == other.alternatePhone &&
        email == other.email &&
        location == other.location &&
        propertyTypeId == other.propertyTypeId &&
        budgetMin == other.budgetMin &&
        budgetMax == other.budgetMax &&
        currency == other.currency &&
        source_ == other.source_ &&
        stage == other.stage &&
        assignedUser == other.assignedUser &&
        priority == other.priority &&
        notes == other.notes &&
        requirementBhk == other.requirementBhk &&
        requirementArea == other.requirementArea &&
        purpose == other.purpose &&
        possessionTimeline == other.possessionTimeline &&
        consentStatus == other.consentStatus &&
        consentRecordedAt == other.consentRecordedAt &&
        doNotContact == other.doNotContact &&
        lostReasonId == other.lostReasonId &&
        lostReasonNote == other.lostReasonNote &&
        convertedAt == other.convertedAt &&
        lostAt == other.lostAt &&
        nextFollowUpAt == other.nextFollowUpAt &&
        archivedAt == other.archivedAt &&
        tags == other.tags &&
        interestedPropertyIds == other.interestedPropertyIds &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, leadNumber.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, phoneRaw.hashCode);
    _$hash = $jc(_$hash, alternatePhone.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, propertyTypeId.hashCode);
    _$hash = $jc(_$hash, budgetMin.hashCode);
    _$hash = $jc(_$hash, budgetMax.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, stage.hashCode);
    _$hash = $jc(_$hash, assignedUser.hashCode);
    _$hash = $jc(_$hash, priority.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, requirementBhk.hashCode);
    _$hash = $jc(_$hash, requirementArea.hashCode);
    _$hash = $jc(_$hash, purpose.hashCode);
    _$hash = $jc(_$hash, possessionTimeline.hashCode);
    _$hash = $jc(_$hash, consentStatus.hashCode);
    _$hash = $jc(_$hash, consentRecordedAt.hashCode);
    _$hash = $jc(_$hash, doNotContact.hashCode);
    _$hash = $jc(_$hash, lostReasonId.hashCode);
    _$hash = $jc(_$hash, lostReasonNote.hashCode);
    _$hash = $jc(_$hash, convertedAt.hashCode);
    _$hash = $jc(_$hash, lostAt.hashCode);
    _$hash = $jc(_$hash, nextFollowUpAt.hashCode);
    _$hash = $jc(_$hash, archivedAt.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jc(_$hash, interestedPropertyIds.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LeadResponse')
          ..add('id', id)
          ..add('leadNumber', leadNumber)
          ..add('name', name)
          ..add('phone', phone)
          ..add('phoneRaw', phoneRaw)
          ..add('alternatePhone', alternatePhone)
          ..add('email', email)
          ..add('location', location)
          ..add('propertyTypeId', propertyTypeId)
          ..add('budgetMin', budgetMin)
          ..add('budgetMax', budgetMax)
          ..add('currency', currency)
          ..add('source_', source_)
          ..add('stage', stage)
          ..add('assignedUser', assignedUser)
          ..add('priority', priority)
          ..add('notes', notes)
          ..add('requirementBhk', requirementBhk)
          ..add('requirementArea', requirementArea)
          ..add('purpose', purpose)
          ..add('possessionTimeline', possessionTimeline)
          ..add('consentStatus', consentStatus)
          ..add('consentRecordedAt', consentRecordedAt)
          ..add('doNotContact', doNotContact)
          ..add('lostReasonId', lostReasonId)
          ..add('lostReasonNote', lostReasonNote)
          ..add('convertedAt', convertedAt)
          ..add('lostAt', lostAt)
          ..add('nextFollowUpAt', nextFollowUpAt)
          ..add('archivedAt', archivedAt)
          ..add('tags', tags)
          ..add('interestedPropertyIds', interestedPropertyIds)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class LeadResponseBuilder
    implements Builder<LeadResponse, LeadResponseBuilder> {
  _$LeadResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _leadNumber;
  String? get leadNumber => _$this._leadNumber;
  set leadNumber(String? leadNumber) => _$this._leadNumber = leadNumber;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _phoneRaw;
  String? get phoneRaw => _$this._phoneRaw;
  set phoneRaw(String? phoneRaw) => _$this._phoneRaw = phoneRaw;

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

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  SourceRefBuilder? _source_;
  SourceRefBuilder get source_ => _$this._source_ ??= SourceRefBuilder();
  set source_(SourceRefBuilder? source_) => _$this._source_ = source_;

  StageRefBuilder? _stage;
  StageRefBuilder get stage => _$this._stage ??= StageRefBuilder();
  set stage(StageRefBuilder? stage) => _$this._stage = stage;

  UserRefBuilder? _assignedUser;
  UserRefBuilder get assignedUser => _$this._assignedUser ??= UserRefBuilder();
  set assignedUser(UserRefBuilder? assignedUser) =>
      _$this._assignedUser = assignedUser;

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

  ConsentStatus? _consentStatus;
  ConsentStatus? get consentStatus => _$this._consentStatus;
  set consentStatus(ConsentStatus? consentStatus) =>
      _$this._consentStatus = consentStatus;

  DateTime? _consentRecordedAt;
  DateTime? get consentRecordedAt => _$this._consentRecordedAt;
  set consentRecordedAt(DateTime? consentRecordedAt) =>
      _$this._consentRecordedAt = consentRecordedAt;

  bool? _doNotContact;
  bool? get doNotContact => _$this._doNotContact;
  set doNotContact(bool? doNotContact) => _$this._doNotContact = doNotContact;

  String? _lostReasonId;
  String? get lostReasonId => _$this._lostReasonId;
  set lostReasonId(String? lostReasonId) => _$this._lostReasonId = lostReasonId;

  String? _lostReasonNote;
  String? get lostReasonNote => _$this._lostReasonNote;
  set lostReasonNote(String? lostReasonNote) =>
      _$this._lostReasonNote = lostReasonNote;

  DateTime? _convertedAt;
  DateTime? get convertedAt => _$this._convertedAt;
  set convertedAt(DateTime? convertedAt) => _$this._convertedAt = convertedAt;

  DateTime? _lostAt;
  DateTime? get lostAt => _$this._lostAt;
  set lostAt(DateTime? lostAt) => _$this._lostAt = lostAt;

  DateTime? _nextFollowUpAt;
  DateTime? get nextFollowUpAt => _$this._nextFollowUpAt;
  set nextFollowUpAt(DateTime? nextFollowUpAt) =>
      _$this._nextFollowUpAt = nextFollowUpAt;

  DateTime? _archivedAt;
  DateTime? get archivedAt => _$this._archivedAt;
  set archivedAt(DateTime? archivedAt) => _$this._archivedAt = archivedAt;

  ListBuilder<TagRef>? _tags;
  ListBuilder<TagRef> get tags => _$this._tags ??= ListBuilder<TagRef>();
  set tags(ListBuilder<TagRef>? tags) => _$this._tags = tags;

  ListBuilder<String>? _interestedPropertyIds;
  ListBuilder<String> get interestedPropertyIds =>
      _$this._interestedPropertyIds ??= ListBuilder<String>();
  set interestedPropertyIds(ListBuilder<String>? interestedPropertyIds) =>
      _$this._interestedPropertyIds = interestedPropertyIds;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  LeadResponseBuilder() {
    LeadResponse._defaults(this);
  }

  LeadResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _leadNumber = $v.leadNumber;
      _name = $v.name;
      _phone = $v.phone;
      _phoneRaw = $v.phoneRaw;
      _alternatePhone = $v.alternatePhone;
      _email = $v.email;
      _location = $v.location;
      _propertyTypeId = $v.propertyTypeId;
      _budgetMin = $v.budgetMin;
      _budgetMax = $v.budgetMax;
      _currency = $v.currency;
      _source_ = $v.source_?.toBuilder();
      _stage = $v.stage.toBuilder();
      _assignedUser = $v.assignedUser?.toBuilder();
      _priority = $v.priority;
      _notes = $v.notes;
      _requirementBhk = $v.requirementBhk;
      _requirementArea = $v.requirementArea;
      _purpose = $v.purpose;
      _possessionTimeline = $v.possessionTimeline;
      _consentStatus = $v.consentStatus;
      _consentRecordedAt = $v.consentRecordedAt;
      _doNotContact = $v.doNotContact;
      _lostReasonId = $v.lostReasonId;
      _lostReasonNote = $v.lostReasonNote;
      _convertedAt = $v.convertedAt;
      _lostAt = $v.lostAt;
      _nextFollowUpAt = $v.nextFollowUpAt;
      _archivedAt = $v.archivedAt;
      _tags = $v.tags.toBuilder();
      _interestedPropertyIds = $v.interestedPropertyIds?.toBuilder();
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadResponse other) {
    _$v = other as _$LeadResponse;
  }

  @override
  void update(void Function(LeadResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadResponse build() => _build();

  _$LeadResponse _build() {
    _$LeadResponse _$result;
    try {
      _$result =
          _$v ??
          _$LeadResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'LeadResponse',
              'id',
            ),
            leadNumber: BuiltValueNullFieldError.checkNotNull(
              leadNumber,
              r'LeadResponse',
              'leadNumber',
            ),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'LeadResponse',
              'name',
            ),
            phone: BuiltValueNullFieldError.checkNotNull(
              phone,
              r'LeadResponse',
              'phone',
            ),
            phoneRaw: phoneRaw,
            alternatePhone: alternatePhone,
            email: email,
            location: location,
            propertyTypeId: propertyTypeId,
            budgetMin: budgetMin,
            budgetMax: budgetMax,
            currency: currency,
            source_: _source_?.build(),
            stage: stage.build(),
            assignedUser: _assignedUser?.build(),
            priority: BuiltValueNullFieldError.checkNotNull(
              priority,
              r'LeadResponse',
              'priority',
            ),
            notes: notes,
            requirementBhk: requirementBhk,
            requirementArea: requirementArea,
            purpose: purpose,
            possessionTimeline: possessionTimeline,
            consentStatus: BuiltValueNullFieldError.checkNotNull(
              consentStatus,
              r'LeadResponse',
              'consentStatus',
            ),
            consentRecordedAt: consentRecordedAt,
            doNotContact: BuiltValueNullFieldError.checkNotNull(
              doNotContact,
              r'LeadResponse',
              'doNotContact',
            ),
            lostReasonId: lostReasonId,
            lostReasonNote: lostReasonNote,
            convertedAt: convertedAt,
            lostAt: lostAt,
            nextFollowUpAt: nextFollowUpAt,
            archivedAt: archivedAt,
            tags: tags.build(),
            interestedPropertyIds: _interestedPropertyIds?.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'LeadResponse',
              'createdAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'LeadResponse',
              'updatedAt',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'LeadResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'source_';
        _source_?.build();
        _$failedField = 'stage';
        stage.build();
        _$failedField = 'assignedUser';
        _assignedUser?.build();

        _$failedField = 'tags';
        tags.build();
        _$failedField = 'interestedPropertyIds';
        _interestedPropertyIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'LeadResponse',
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
