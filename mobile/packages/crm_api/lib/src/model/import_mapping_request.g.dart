// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_mapping_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportMappingRequest extends ImportMappingRequest {
  @override
  final BuiltMap<String, String?> columnMapping;

  factory _$ImportMappingRequest([
    void Function(ImportMappingRequestBuilder)? updates,
  ]) => (ImportMappingRequestBuilder()..update(updates))._build();

  _$ImportMappingRequest._({required this.columnMapping}) : super._();
  @override
  ImportMappingRequest rebuild(
    void Function(ImportMappingRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ImportMappingRequestBuilder toBuilder() =>
      ImportMappingRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportMappingRequest &&
        columnMapping == other.columnMapping;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, columnMapping.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'ImportMappingRequest',
    )..add('columnMapping', columnMapping)).toString();
  }
}

class ImportMappingRequestBuilder
    implements Builder<ImportMappingRequest, ImportMappingRequestBuilder> {
  _$ImportMappingRequest? _$v;

  MapBuilder<String, String?>? _columnMapping;
  MapBuilder<String, String?> get columnMapping =>
      _$this._columnMapping ??= MapBuilder<String, String?>();
  set columnMapping(MapBuilder<String, String?>? columnMapping) =>
      _$this._columnMapping = columnMapping;

  ImportMappingRequestBuilder() {
    ImportMappingRequest._defaults(this);
  }

  ImportMappingRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _columnMapping = $v.columnMapping.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportMappingRequest other) {
    _$v = other as _$ImportMappingRequest;
  }

  @override
  void update(void Function(ImportMappingRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportMappingRequest build() => _build();

  _$ImportMappingRequest _build() {
    _$ImportMappingRequest _$result;
    try {
      _$result =
          _$v ?? _$ImportMappingRequest._(columnMapping: columnMapping.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'columnMapping';
        columnMapping.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ImportMappingRequest',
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
