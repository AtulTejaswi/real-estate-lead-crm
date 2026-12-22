// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_visit_response_property.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SiteVisitResponseProperty extends SiteVisitResponseProperty {
  @override
  final String id;
  @override
  final String name;

  factory _$SiteVisitResponseProperty([
    void Function(SiteVisitResponsePropertyBuilder)? updates,
  ]) => (SiteVisitResponsePropertyBuilder()..update(updates))._build();

  _$SiteVisitResponseProperty._({required this.id, required this.name})
    : super._();
  @override
  SiteVisitResponseProperty rebuild(
    void Function(SiteVisitResponsePropertyBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  SiteVisitResponsePropertyBuilder toBuilder() =>
      SiteVisitResponsePropertyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SiteVisitResponseProperty &&
        id == other.id &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SiteVisitResponseProperty')
          ..add('id', id)
          ..add('name', name))
        .toString();
  }
}

class SiteVisitResponsePropertyBuilder
    implements
        Builder<SiteVisitResponseProperty, SiteVisitResponsePropertyBuilder> {
  _$SiteVisitResponseProperty? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SiteVisitResponsePropertyBuilder() {
    SiteVisitResponseProperty._defaults(this);
  }

  SiteVisitResponsePropertyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SiteVisitResponseProperty other) {
    _$v = other as _$SiteVisitResponseProperty;
  }

  @override
  void update(void Function(SiteVisitResponsePropertyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SiteVisitResponseProperty build() => _build();

  _$SiteVisitResponseProperty _build() {
    final _$result =
        _$v ??
        _$SiteVisitResponseProperty._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'SiteVisitResponseProperty',
            'id',
          ),
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'SiteVisitResponseProperty',
            'name',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
