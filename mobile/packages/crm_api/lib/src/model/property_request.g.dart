// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PropertyRequest extends PropertyRequest {
  @override
  final String name;
  @override
  final String? propertyTypeId;
  @override
  final String? location;
  @override
  final num? priceMin;
  @override
  final num? priceMax;
  @override
  final String? currency;
  @override
  final PropertyStatus? status;
  @override
  final String? reraRegistrationNumber;
  @override
  final String? notes;

  factory _$PropertyRequest([void Function(PropertyRequestBuilder)? updates]) =>
      (PropertyRequestBuilder()..update(updates))._build();

  _$PropertyRequest._({
    required this.name,
    this.propertyTypeId,
    this.location,
    this.priceMin,
    this.priceMax,
    this.currency,
    this.status,
    this.reraRegistrationNumber,
    this.notes,
  }) : super._();
  @override
  PropertyRequest rebuild(void Function(PropertyRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PropertyRequestBuilder toBuilder() => PropertyRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PropertyRequest &&
        name == other.name &&
        propertyTypeId == other.propertyTypeId &&
        location == other.location &&
        priceMin == other.priceMin &&
        priceMax == other.priceMax &&
        currency == other.currency &&
        status == other.status &&
        reraRegistrationNumber == other.reraRegistrationNumber &&
        notes == other.notes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, propertyTypeId.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, priceMin.hashCode);
    _$hash = $jc(_$hash, priceMax.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, reraRegistrationNumber.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PropertyRequest')
          ..add('name', name)
          ..add('propertyTypeId', propertyTypeId)
          ..add('location', location)
          ..add('priceMin', priceMin)
          ..add('priceMax', priceMax)
          ..add('currency', currency)
          ..add('status', status)
          ..add('reraRegistrationNumber', reraRegistrationNumber)
          ..add('notes', notes))
        .toString();
  }
}

class PropertyRequestBuilder
    implements Builder<PropertyRequest, PropertyRequestBuilder> {
  _$PropertyRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _propertyTypeId;
  String? get propertyTypeId => _$this._propertyTypeId;
  set propertyTypeId(String? propertyTypeId) =>
      _$this._propertyTypeId = propertyTypeId;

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

  PropertyRequestBuilder() {
    PropertyRequest._defaults(this);
  }

  PropertyRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _propertyTypeId = $v.propertyTypeId;
      _location = $v.location;
      _priceMin = $v.priceMin;
      _priceMax = $v.priceMax;
      _currency = $v.currency;
      _status = $v.status;
      _reraRegistrationNumber = $v.reraRegistrationNumber;
      _notes = $v.notes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PropertyRequest other) {
    _$v = other as _$PropertyRequest;
  }

  @override
  void update(void Function(PropertyRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PropertyRequest build() => _build();

  _$PropertyRequest _build() {
    final _$result =
        _$v ??
        _$PropertyRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'PropertyRequest',
            'name',
          ),
          propertyTypeId: propertyTypeId,
          location: location,
          priceMin: priceMin,
          priceMax: priceMax,
          currency: currency,
          status: status,
          reraRegistrationNumber: reraRegistrationNumber,
          notes: notes,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
