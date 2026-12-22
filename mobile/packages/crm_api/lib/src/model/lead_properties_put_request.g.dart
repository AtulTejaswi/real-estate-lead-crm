// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_properties_put_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadPropertiesPutRequest extends LeadPropertiesPutRequest {
  @override
  final BuiltSet<String> propertyIds;

  factory _$LeadPropertiesPutRequest([
    void Function(LeadPropertiesPutRequestBuilder)? updates,
  ]) => (LeadPropertiesPutRequestBuilder()..update(updates))._build();

  _$LeadPropertiesPutRequest._({required this.propertyIds}) : super._();
  @override
  LeadPropertiesPutRequest rebuild(
    void Function(LeadPropertiesPutRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  LeadPropertiesPutRequestBuilder toBuilder() =>
      LeadPropertiesPutRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadPropertiesPutRequest &&
        propertyIds == other.propertyIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, propertyIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'LeadPropertiesPutRequest',
    )..add('propertyIds', propertyIds)).toString();
  }
}

class LeadPropertiesPutRequestBuilder
    implements
        Builder<LeadPropertiesPutRequest, LeadPropertiesPutRequestBuilder> {
  _$LeadPropertiesPutRequest? _$v;

  SetBuilder<String>? _propertyIds;
  SetBuilder<String> get propertyIds =>
      _$this._propertyIds ??= SetBuilder<String>();
  set propertyIds(SetBuilder<String>? propertyIds) =>
      _$this._propertyIds = propertyIds;

  LeadPropertiesPutRequestBuilder() {
    LeadPropertiesPutRequest._defaults(this);
  }

  LeadPropertiesPutRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _propertyIds = $v.propertyIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadPropertiesPutRequest other) {
    _$v = other as _$LeadPropertiesPutRequest;
  }

  @override
  void update(void Function(LeadPropertiesPutRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadPropertiesPutRequest build() => _build();

  _$LeadPropertiesPutRequest _build() {
    _$LeadPropertiesPutRequest _$result;
    try {
      _$result =
          _$v ?? _$LeadPropertiesPutRequest._(propertyIds: propertyIds.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'propertyIds';
        propertyIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'LeadPropertiesPutRequest',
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
