// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'named_item_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NamedItemRequest extends NamedItemRequest {
  @override
  final String name;
  @override
  final bool? active;

  factory _$NamedItemRequest([
    void Function(NamedItemRequestBuilder)? updates,
  ]) => (NamedItemRequestBuilder()..update(updates))._build();

  _$NamedItemRequest._({required this.name, this.active}) : super._();
  @override
  NamedItemRequest rebuild(void Function(NamedItemRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NamedItemRequestBuilder toBuilder() =>
      NamedItemRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NamedItemRequest &&
        name == other.name &&
        active == other.active;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NamedItemRequest')
          ..add('name', name)
          ..add('active', active))
        .toString();
  }
}

class NamedItemRequestBuilder
    implements Builder<NamedItemRequest, NamedItemRequestBuilder> {
  _$NamedItemRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  NamedItemRequestBuilder() {
    NamedItemRequest._defaults(this);
  }

  NamedItemRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _active = $v.active;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NamedItemRequest other) {
    _$v = other as _$NamedItemRequest;
  }

  @override
  void update(void Function(NamedItemRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NamedItemRequest build() => _build();

  _$NamedItemRequest _build() {
    final _$result =
        _$v ??
        _$NamedItemRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'NamedItemRequest',
            'name',
          ),
          active: active,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
