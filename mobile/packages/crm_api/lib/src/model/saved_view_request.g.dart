// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_view_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SavedViewRequest extends SavedViewRequest {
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

  factory _$SavedViewRequest([
    void Function(SavedViewRequestBuilder)? updates,
  ]) => (SavedViewRequestBuilder()..update(updates))._build();

  _$SavedViewRequest._({
    required this.name,
    required this.resource,
    required this.filters,
    this.sort,
    this.isDefault,
  }) : super._();
  @override
  SavedViewRequest rebuild(void Function(SavedViewRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SavedViewRequestBuilder toBuilder() =>
      SavedViewRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SavedViewRequest &&
        name == other.name &&
        resource == other.resource &&
        filters == other.filters &&
        sort == other.sort &&
        isDefault == other.isDefault;
  }

  @override
  int get hashCode {
    var _$hash = 0;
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
    return (newBuiltValueToStringHelper(r'SavedViewRequest')
          ..add('name', name)
          ..add('resource', resource)
          ..add('filters', filters)
          ..add('sort', sort)
          ..add('isDefault', isDefault))
        .toString();
  }
}

class SavedViewRequestBuilder
    implements Builder<SavedViewRequest, SavedViewRequestBuilder> {
  _$SavedViewRequest? _$v;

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

  SavedViewRequestBuilder() {
    SavedViewRequest._defaults(this);
  }

  SavedViewRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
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
  void replace(SavedViewRequest other) {
    _$v = other as _$SavedViewRequest;
  }

  @override
  void update(void Function(SavedViewRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SavedViewRequest build() => _build();

  _$SavedViewRequest _build() {
    _$SavedViewRequest _$result;
    try {
      _$result =
          _$v ??
          _$SavedViewRequest._(
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'SavedViewRequest',
              'name',
            ),
            resource: BuiltValueNullFieldError.checkNotNull(
              resource,
              r'SavedViewRequest',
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
          r'SavedViewRequest',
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
