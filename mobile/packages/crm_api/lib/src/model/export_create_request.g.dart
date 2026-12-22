// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExportCreateRequest extends ExportCreateRequest {
  @override
  final ExportResource resource;
  @override
  final BuiltMap<String, JsonObject?>? filters;
  @override
  final String? sort;

  factory _$ExportCreateRequest([
    void Function(ExportCreateRequestBuilder)? updates,
  ]) => (ExportCreateRequestBuilder()..update(updates))._build();

  _$ExportCreateRequest._({required this.resource, this.filters, this.sort})
    : super._();
  @override
  ExportCreateRequest rebuild(
    void Function(ExportCreateRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ExportCreateRequestBuilder toBuilder() =>
      ExportCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExportCreateRequest &&
        resource == other.resource &&
        filters == other.filters &&
        sort == other.sort;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, resource.hashCode);
    _$hash = $jc(_$hash, filters.hashCode);
    _$hash = $jc(_$hash, sort.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExportCreateRequest')
          ..add('resource', resource)
          ..add('filters', filters)
          ..add('sort', sort))
        .toString();
  }
}

class ExportCreateRequestBuilder
    implements Builder<ExportCreateRequest, ExportCreateRequestBuilder> {
  _$ExportCreateRequest? _$v;

  ExportResource? _resource;
  ExportResource? get resource => _$this._resource;
  set resource(ExportResource? resource) => _$this._resource = resource;

  MapBuilder<String, JsonObject?>? _filters;
  MapBuilder<String, JsonObject?> get filters =>
      _$this._filters ??= MapBuilder<String, JsonObject?>();
  set filters(MapBuilder<String, JsonObject?>? filters) =>
      _$this._filters = filters;

  String? _sort;
  String? get sort => _$this._sort;
  set sort(String? sort) => _$this._sort = sort;

  ExportCreateRequestBuilder() {
    ExportCreateRequest._defaults(this);
  }

  ExportCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _resource = $v.resource;
      _filters = $v.filters?.toBuilder();
      _sort = $v.sort;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExportCreateRequest other) {
    _$v = other as _$ExportCreateRequest;
  }

  @override
  void update(void Function(ExportCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExportCreateRequest build() => _build();

  _$ExportCreateRequest _build() {
    _$ExportCreateRequest _$result;
    try {
      _$result =
          _$v ??
          _$ExportCreateRequest._(
            resource: BuiltValueNullFieldError.checkNotNull(
              resource,
              r'ExportCreateRequest',
              'resource',
            ),
            filters: _filters?.build(),
            sort: sort,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'filters';
        _filters?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ExportCreateRequest',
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
