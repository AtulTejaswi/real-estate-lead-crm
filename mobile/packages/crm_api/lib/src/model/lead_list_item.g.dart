// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_list_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadListItem extends LeadListItem {
  @override
  final String id;
  @override
  final String leadNumber;
  @override
  final String name;
  @override
  final String phone;
  @override
  final String? email;
  @override
  final StageRef stage;
  @override
  final SourceRef? source_;
  @override
  final UserRef? assignedUser;
  @override
  final LeadPriority priority;
  @override
  final DateTime? nextFollowUpAt;
  @override
  final bool doNotContact;
  @override
  final DateTime? archivedAt;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$LeadListItem([void Function(LeadListItemBuilder)? updates]) =>
      (LeadListItemBuilder()..update(updates))._build();

  _$LeadListItem._({
    required this.id,
    required this.leadNumber,
    required this.name,
    required this.phone,
    this.email,
    required this.stage,
    this.source_,
    this.assignedUser,
    required this.priority,
    this.nextFollowUpAt,
    required this.doNotContact,
    this.archivedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  LeadListItem rebuild(void Function(LeadListItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LeadListItemBuilder toBuilder() => LeadListItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadListItem &&
        id == other.id &&
        leadNumber == other.leadNumber &&
        name == other.name &&
        phone == other.phone &&
        email == other.email &&
        stage == other.stage &&
        source_ == other.source_ &&
        assignedUser == other.assignedUser &&
        priority == other.priority &&
        nextFollowUpAt == other.nextFollowUpAt &&
        doNotContact == other.doNotContact &&
        archivedAt == other.archivedAt &&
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
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, stage.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, assignedUser.hashCode);
    _$hash = $jc(_$hash, priority.hashCode);
    _$hash = $jc(_$hash, nextFollowUpAt.hashCode);
    _$hash = $jc(_$hash, doNotContact.hashCode);
    _$hash = $jc(_$hash, archivedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LeadListItem')
          ..add('id', id)
          ..add('leadNumber', leadNumber)
          ..add('name', name)
          ..add('phone', phone)
          ..add('email', email)
          ..add('stage', stage)
          ..add('source_', source_)
          ..add('assignedUser', assignedUser)
          ..add('priority', priority)
          ..add('nextFollowUpAt', nextFollowUpAt)
          ..add('doNotContact', doNotContact)
          ..add('archivedAt', archivedAt)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class LeadListItemBuilder
    implements Builder<LeadListItem, LeadListItemBuilder> {
  _$LeadListItem? _$v;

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

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  StageRefBuilder? _stage;
  StageRefBuilder get stage => _$this._stage ??= StageRefBuilder();
  set stage(StageRefBuilder? stage) => _$this._stage = stage;

  SourceRefBuilder? _source_;
  SourceRefBuilder get source_ => _$this._source_ ??= SourceRefBuilder();
  set source_(SourceRefBuilder? source_) => _$this._source_ = source_;

  UserRefBuilder? _assignedUser;
  UserRefBuilder get assignedUser => _$this._assignedUser ??= UserRefBuilder();
  set assignedUser(UserRefBuilder? assignedUser) =>
      _$this._assignedUser = assignedUser;

  LeadPriority? _priority;
  LeadPriority? get priority => _$this._priority;
  set priority(LeadPriority? priority) => _$this._priority = priority;

  DateTime? _nextFollowUpAt;
  DateTime? get nextFollowUpAt => _$this._nextFollowUpAt;
  set nextFollowUpAt(DateTime? nextFollowUpAt) =>
      _$this._nextFollowUpAt = nextFollowUpAt;

  bool? _doNotContact;
  bool? get doNotContact => _$this._doNotContact;
  set doNotContact(bool? doNotContact) => _$this._doNotContact = doNotContact;

  DateTime? _archivedAt;
  DateTime? get archivedAt => _$this._archivedAt;
  set archivedAt(DateTime? archivedAt) => _$this._archivedAt = archivedAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  LeadListItemBuilder() {
    LeadListItem._defaults(this);
  }

  LeadListItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _leadNumber = $v.leadNumber;
      _name = $v.name;
      _phone = $v.phone;
      _email = $v.email;
      _stage = $v.stage.toBuilder();
      _source_ = $v.source_?.toBuilder();
      _assignedUser = $v.assignedUser?.toBuilder();
      _priority = $v.priority;
      _nextFollowUpAt = $v.nextFollowUpAt;
      _doNotContact = $v.doNotContact;
      _archivedAt = $v.archivedAt;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadListItem other) {
    _$v = other as _$LeadListItem;
  }

  @override
  void update(void Function(LeadListItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadListItem build() => _build();

  _$LeadListItem _build() {
    _$LeadListItem _$result;
    try {
      _$result =
          _$v ??
          _$LeadListItem._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'LeadListItem',
              'id',
            ),
            leadNumber: BuiltValueNullFieldError.checkNotNull(
              leadNumber,
              r'LeadListItem',
              'leadNumber',
            ),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'LeadListItem',
              'name',
            ),
            phone: BuiltValueNullFieldError.checkNotNull(
              phone,
              r'LeadListItem',
              'phone',
            ),
            email: email,
            stage: stage.build(),
            source_: _source_?.build(),
            assignedUser: _assignedUser?.build(),
            priority: BuiltValueNullFieldError.checkNotNull(
              priority,
              r'LeadListItem',
              'priority',
            ),
            nextFollowUpAt: nextFollowUpAt,
            doNotContact: BuiltValueNullFieldError.checkNotNull(
              doNotContact,
              r'LeadListItem',
              'doNotContact',
            ),
            archivedAt: archivedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'LeadListItem',
              'createdAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'LeadListItem',
              'updatedAt',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'LeadListItem',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'stage';
        stage.build();
        _$failedField = 'source_';
        _source_?.build();
        _$failedField = 'assignedUser';
        _assignedUser?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'LeadListItem',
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
