// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PropertyPage extends PropertyPage {
  @override
  final BuiltList<PropertyResponse> items;
  @override
  final PageMeta page;

  factory _$PropertyPage([void Function(PropertyPageBuilder)? updates]) =>
      (PropertyPageBuilder()..update(updates))._build();

  _$PropertyPage._({required this.items, required this.page}) : super._();
  @override
  PropertyPage rebuild(void Function(PropertyPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PropertyPageBuilder toBuilder() => PropertyPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PropertyPage && items == other.items && page == other.page;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, page.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PropertyPage')
          ..add('items', items)
          ..add('page', page))
        .toString();
  }
}

class PropertyPageBuilder
    implements Builder<PropertyPage, PropertyPageBuilder> {
  _$PropertyPage? _$v;

  ListBuilder<PropertyResponse>? _items;
  ListBuilder<PropertyResponse> get items =>
      _$this._items ??= ListBuilder<PropertyResponse>();
  set items(ListBuilder<PropertyResponse>? items) => _$this._items = items;

  PageMetaBuilder? _page;
  PageMetaBuilder get page => _$this._page ??= PageMetaBuilder();
  set page(PageMetaBuilder? page) => _$this._page = page;

  PropertyPageBuilder() {
    PropertyPage._defaults(this);
  }

  PropertyPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _page = $v.page.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PropertyPage other) {
    _$v = other as _$PropertyPage;
  }

  @override
  void update(void Function(PropertyPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PropertyPage build() => _build();

  _$PropertyPage _build() {
    _$PropertyPage _$result;
    try {
      _$result =
          _$v ?? _$PropertyPage._(items: items.build(), page: page.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'page';
        page.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'PropertyPage',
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
