// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PropertyResponse extends PropertyResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final TagRef? propertyType;
  @override
  final String? location;
  @override
  final num? priceMin;
  @override
  final num? priceMax;
  @override
  final String? currency;
  @override
  final PropertyStatus status;
  @override
  final String? reraRegistrationNumber;
  @override
  final String? notes;
  @override
  final BuiltList<LeadRef>? linkedLeads;
  @override
  final DateTime? archivedAt;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int version;

  factory _$PropertyResponse([
    void Function(PropertyResponseBuilder)? updates,
  ]) => (PropertyResponseBuilder()..update(updates))._build();

  _$PropertyResponse._({
    required this.id,
    required this.name,
    this.propertyType,
    this.location,
    this.priceMin,
    this.priceMax,
    this.currency,
    required this.status,
    this.reraRegistrationNumber,
    this.notes,
    this.linkedLeads,
    this.archivedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  }) : super._();
  @override
  PropertyResponse rebuild(void Function(PropertyResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PropertyResponseBuilder toBuilder() =>
      PropertyResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PropertyResponse &&
        id == other.id &&
        name == other.name &&
        propertyType == other.propertyType &&
        location == other.location &&
        priceMin == other.priceMin &&
        priceMax == other.priceMax &&
        currency == other.currency &&
        status == other.status &&
        reraRegistrationNumber == other.reraRegistrationNumber &&
        notes == other.notes &&
        linkedLeads == other.linkedLeads &&
        archivedAt == other.archivedAt &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, propertyType.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, priceMin.hashCode);
    _$hash = $jc(_$hash, priceMax.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, reraRegistrationNumber.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, linkedLeads.hashCode);
    _$hash = $jc(_$hash, archivedAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PropertyResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('propertyType', propertyType)
          ..add('location', location)
          ..add('priceMin', priceMin)
          ..add('priceMax', priceMax)
          ..add('currency', currency)
          ..add('status', status)
          ..add('reraRegistrationNumber', reraRegistrationNumber)
          ..add('notes', notes)
          ..add('linkedLeads', linkedLeads)
          ..add('archivedAt', archivedAt)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class PropertyResponseBuilder
    implements Builder<PropertyResponse, PropertyResponseBuilder> {
  _$PropertyResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  TagRefBuilder? _propertyType;
  TagRefBuilder get propertyType => _$this._propertyType ??= TagRefBuilder();
  set propertyType(TagRefBuilder? propertyType) =>
      _$this._propertyType = propertyType;

  String? _location;
  String? get location => _$this._location;
  set location(String? location) => _$this._location = location;

  num? _priceMin;
  num? get priceMin => _$this._priceMin;
  set priceMin(num? priceMin) => _$this._priceMin = priceMin;

  num? _priceMax;
  num? get priceMax => _$this._priceMax;
  set priceMax(num? priceMax) => _$this._priceMax = priceMax;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  PropertyStatus? _status;
  PropertyStatus? get status => _$this._status;
  set status(PropertyStatus? status) => _$this._status = status;

  String? _reraRegistrationNumber;
  String? get reraRegistrationNumber => _$this._reraRegistrationNumber;
  set reraRegistrationNumber(String? reraRegistrationNumber) =>
      _$this._reraRegistrationNumber = reraRegistrationNumber;

  String? _notes;
  String? get notes => _$this._notes;
  set notes(String? notes) => _$this._notes = notes;

  ListBuilder<LeadRef>? _linkedLeads;
  ListBuilder<LeadRef> get linkedLeads =>
      _$this._linkedLeads ??= ListBuilder<LeadRef>();
  set linkedLeads(ListBuilder<LeadRef>? linkedLeads) =>
      _$this._linkedLeads = linkedLeads;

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

  PropertyResponseBuilder() {
    PropertyResponse._defaults(this);
  }

  PropertyResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _propertyType = $v.propertyType?.toBuilder();
      _location = $v.location;
      _priceMin = $v.priceMin;
      _priceMax = $v.priceMax;
      _currency = $v.currency;
      _status = $v.status;
      _reraRegistrationNumber = $v.reraRegistrationNumber;
      _notes = $v.notes;
      _linkedLeads = $v.linkedLeads?.toBuilder();
      _archivedAt = $v.archivedAt;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PropertyResponse other) {
    _$v = other as _$PropertyResponse;
  }

  @override
  void update(void Function(PropertyResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PropertyResponse build() => _build();

  _$PropertyResponse _build() {
    _$PropertyResponse _$result;
    try {
      _$result =
          _$v ??
          _$PropertyResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'PropertyResponse',
              'id',
            ),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'PropertyResponse',
              'name',
            ),
            propertyType: _propertyType?.build(),
            location: location,
            priceMin: priceMin,
            priceMax: priceMax,
            currency: currency,
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'PropertyResponse',
              'status',
            ),
            reraRegistrationNumber: reraRegistrationNumber,
            notes: notes,
            linkedLeads: _linkedLeads?.build(),
            archivedAt: archivedAt,
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'PropertyResponse',
              'createdAt',
            ),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt,
              r'PropertyResponse',
              'updatedAt',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'PropertyResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'propertyType';
        _propertyType?.build();

        _$failedField = 'linkedLeads';
        _linkedLeads?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'PropertyResponse',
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
