// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_request_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyRequestResponse extends PrivacyRequestResponse {
  @override
  final String id;
  @override
  final PrivacyRequestType type;
  @override
  final PrivacyRequestStatus status;
  @override
  final String subjectName;
  @override
  final String? subjectPhone;
  @override
  final String? subjectEmail;
  @override
  final String? details;
  @override
  final String? outcome;
  @override
  final UserRef? handledBy;
  @override
  final DateTime? dueAt;
  @override
  final DateTime? completedAt;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$PrivacyRequestResponse([
    void Function(PrivacyRequestResponseBuilder)? updates,
  ]) => (PrivacyRequestResponseBuilder()..update(updates))._build();

  _$PrivacyRequestResponse._({
    required this.id,
    required this.type,
    required this.status,
    required this.subjectName,
    this.subjectPhone,
    this.subjectEmail,
    this.details,
    this.outcome,
    this.handledBy,
    this.dueAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  PrivacyRequestResponse rebuild(
    void Function(PrivacyRequestResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  PrivacyRequestResponseBuilder toBuilder() =>
      PrivacyRequestResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyRequestResponse &&
        id == other.id &&
        type == other.type &&
        status == other.status &&
        subjectName == other.subjectName &&
        subjectPhone == other.subjectPhone &&
        subjectEmail == other.subjectEmail &&
        details == other.details &&
        outcome == other.outcome &&
        handledBy == other.handledBy &&
        dueAt == other.dueAt &&
        completedAt == other.completedAt &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, subjectName.hashCode);
    _$hash = $jc(_$hash, subjectPhone.hashCode);
    _$hash = $jc(_$hash, subjectEmail.hashCode);
    _$hash = $jc(_$hash, details.hashCode);
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, handledBy.hashCode);
    _$hash = $jc(_$hash, dueAt.hashCode);
    _$hash = $jc(_$hash, completedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyRequestResponse')
          ..add('id', id)
          ..add('type', type)
          ..add('status', status)
          ..add('subjectName', subjectName)
          ..add('subjectPhone', subjectPhone)
          ..add('subjectEmail', subjectEmail)
          ..add('details', details)
          ..add('outcome', outcome)
          ..add('handledBy', handledBy)
          ..add('dueAt', dueAt)
          ..add('completedAt', completedAt)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class PrivacyRequestResponseBuilder
    implements Builder<PrivacyRequestResponse, PrivacyRequestResponseBuilder> {
  _$PrivacyRequestResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  PrivacyRequestType? _type;
  PrivacyRequestType? get type => _$this._type;
  set type(PrivacyRequestType? type) => _$this._type = type;

  PrivacyRequestStatus? _status;
  PrivacyRequestStatus? get status => _$this._status;
  set status(PrivacyRequestStatus? status) => _$this._status = status;

  String? _subjectName;
  String? get subjectName => _$this._subjectName;
  set subjectName(String? subjectName) => _$this._subjectName = subjectName;

  String? _subjectPhone;
  String? get subjectPhone => _$this._subjectPhone;
  set subjectPhone(String? subjectPhone) => _$this._subjectPhone = subjectPhone;

  String? _subjectEmail;
  String? get subjectEmail => _$this._subjectEmail;
  set subjectEmail(String? subjectEmail) => _$this._subjectEmail = subjectEmail;

  String? _details;
  String? get details => _$this._details;
  set details(String? details) => _$this._details = details;

  String? _outcome;
  String? get outcome => _$this._outcome;
  set outcome(String? outcome) => _$this._outcome = outcome;

  UserRefBuilder? _handledBy;
  UserRefBuilder get handledBy => _$this._handledBy ??= UserRefBuilder();
  set handledBy(UserRefBuilder? handledBy) => _$this._handledBy = handledBy;

  DateTime? _dueAt;
  DateTime? get dueAt => _$this._dueAt;
  set dueAt(DateTime? dueAt) => _$this._dueAt = dueAt;

  DateTime? _completedAt;
  DateTime? get completedAt => _$this._completedAt;
  set completedAt(DateTime? completedAt) => _$this._completedAt = completedAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  PrivacyRequestResponseBuilder() {
    PrivacyRequestResponse._defaults(this);
  }

  PrivacyRequestResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _status = $v.status;
      _subjectName = $v.subjectName;
      _subjectPhone = $v.subjectPhone;
      _subjectEmail = $v.subjectEmail;
      _details = $v.details;
      _outcome = $v.outcome;
      _handledBy = $v.handledBy?.toBuilder();
      _dueAt = $v.dueAt;
      _completedAt = $v.completedAt;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyRequestResponse other) {
    _$v = other as _$PrivacyRequestResponse;
  }

  @override
  void update(void Function(PrivacyRequestResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyRequestResponse build() => _build();

  _$PrivacyRequestResponse _build() {
    _$PrivacyRequestResponse _$result;
    try {
      _$result =
          _$v ??
          _$PrivacyRequestResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'PrivacyRequestResponse',
              'id',
            ),
            type: BuiltValueNullFieldError.checkNotNull(
              type,
              r'PrivacyRequestResponse',
              'type',
            ),
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'PrivacyRequestResponse',
              'status',
            ),
            subjectName: BuiltValueNullFieldError.checkNotNull(
              subjectName,
              r'PrivacyRequestResponse',
              'subjectName',
            ),
            subjectPhone: subjectPhone,
            subjectEmail: subjectEmail,
            details: details,
            outcome: outcome,
            handledBy: _handledBy?.build(),
            dueAt: dueAt,
            completedAt: completedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'PrivacyRequestResponse',
              'createdAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'PrivacyRequestResponse',
              'updatedAt',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'PrivacyRequestResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'handledBy';
        _handledBy?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'PrivacyRequestResponse',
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
