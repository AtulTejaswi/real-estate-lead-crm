// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_view_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SavedViewResponse extends SavedViewResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final SavedViewResource resource;
  @override
  final BuiltMap<String, JsonObject?> filters;
  @override
  final String? sort;
  @override
  final bool? isDefault;

  factory _$SavedViewResponse([
    void Function(SavedViewResponseBuilder)? updates,
  ]) => (SavedViewResponseBuilder()..update(updates))._build();

  _$SavedViewResponse._({
    required this.id,
    required this.name,
    required this.resource,
    required this.filters,
    this.sort,
    this.isDefault,
  }) : super._();
  @override
  SavedViewResponse rebuild(void Function(SavedViewResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SavedViewResponseBuilder toBuilder() =>
      SavedViewResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SavedViewResponse &&
        id == other.id &&
        name == other.name &&
        resource == other.resource &&
        filters == other.filters &&
        sort == other.sort &&
        isDefault == other.isDefault;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, resource.hashCode);
    _$hash = $jc(_$hash, filters.hashCode);
    _$hash = $jc(_$hash, sort.hashCode);
    _$hash = $jc(_$hash, isDefault.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SavedViewResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('resource', resource)
          ..add('filters', filters)
          ..add('sort', sort)
          ..add('isDefault', isDefault))
        .toString();
  }
}

class SavedViewResponseBuilder
    implements Builder<SavedViewResponse, SavedViewResponseBuilder> {
  _$SavedViewResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SavedViewResource? _resource;
  SavedViewResource? get resource => _$this._resource;
  set resource(SavedViewResource? resource) => _$this._resource = resource;

  MapBuilder<String, JsonObject?>? _filters;
  MapBuilder<String, JsonObject?> get filters =>
      _$this._filters ??= MapBuilder<String, JsonObject?>();
  set filters(MapBuilder<String, JsonObject?>? filters) =>
      _$this._filters = filters;

  String? _sort;
  String? get sort => _$this._sort;
  set sort(String? sort) => _$this._sort = sort;

  bool? _isDefault;
  bool? get isDefault => _$this._isDefault;
  set isDefault(bool? isDefault) => _$this._isDefault = isDefault;

  SavedViewResponseBuilder() {
    SavedViewResponse._defaults(this);
  }

  SavedViewResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _resource = $v.resource;
      _filters = $v.filters.toBuilder();
      _sort = $v.sort;
      _isDefault = $v.isDefault;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SavedViewResponse other) {
    _$v = other as _$SavedViewResponse;
  }

  @override
  void update(void Function(SavedViewResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SavedViewResponse build() => _build();

  _$SavedViewResponse _build() {
    _$SavedViewResponse _$result;
    try {
      _$result =
          _$v ??
          _$SavedViewResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'SavedViewResponse',
              'id',
            ),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'SavedViewResponse',
              'name',
            ),
            resource: BuiltValueNullFieldError.checkNotNull(
              resource,
              r'SavedViewResponse',
              'resource',
            ),
            filters: filters.build(),
            sort: sort,
            isDefault: isDefault,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'filters';
        filters.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SavedViewResponse',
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
