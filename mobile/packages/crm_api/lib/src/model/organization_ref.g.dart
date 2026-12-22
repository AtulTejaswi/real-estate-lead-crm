// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrganizationRef extends OrganizationRef {
  @override
  final String id;
  @override
  final String name;
  @override
  final String slug;
  @override
  final String timezone;
  @override
  final String currency;

  factory _$OrganizationRef([void Function(OrganizationRefBuilder)? updates]) =>
      (OrganizationRefBuilder()..update(updates))._build();

  _$OrganizationRef._({
    required this.id,
    required this.name,
    required this.slug,
    required this.timezone,
    required this.currency,
  }) : super._();
  @override
  OrganizationRef rebuild(void Function(OrganizationRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OrganizationRefBuilder toBuilder() => OrganizationRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrganizationRef &&
        id == other.id &&
        name == other.name &&
        slug == other.slug &&
        timezone == other.timezone &&
        currency == other.currency;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, slug.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrganizationRef')
          ..add('id', id)
          ..add('name', name)
          ..add('slug', slug)
          ..add('timezone', timezone)
          ..add('currency', currency))
        .toString();
  }
}

class OrganizationRefBuilder
    implements Builder<OrganizationRef, OrganizationRefBuilder> {
  _$OrganizationRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _slug;
  String? get slug => _$this._slug;
  set slug(String? slug) => _$this._slug = slug;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  OrganizationRefBuilder() {
    OrganizationRef._defaults(this);
  }

  OrganizationRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _slug = $v.slug;
      _timezone = $v.timezone;
      _currency = $v.currency;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrganizationRef other) {
    _$v = other as _$OrganizationRef;
  }

  @override
  void update(void Function(OrganizationRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrganizationRef build() => _build();

  _$OrganizationRef _build() {
    final _$result =
        _$v ??
        _$OrganizationRef._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'OrganizationRef',
            'id',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'OrganizationRef',
            'name',
          ),
          slug: BuiltValueNullFieldError.checkNotNull(
            slug,
            r'OrganizationRef',
            'slug',
          ),
          timezone: BuiltValueNullFieldError.checkNotNull(
            timezone,
            r'OrganizationRef',
            'timezone',
          ),
          currency: BuiltValueNullFieldError.checkNotNull(
            currency,
            r'OrganizationRef',
            'currency',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
