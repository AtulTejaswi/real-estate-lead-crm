// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LeadPage extends LeadPage {
  @override
  final BuiltList<LeadListItem> items;
  @override
  final PageMeta page;

  factory _$LeadPage([void Function(LeadPageBuilder)? updates]) =>
      (LeadPageBuilder()..update(updates))._build();

  _$LeadPage._({required this.items, required this.page}) : super._();
  @override
  LeadPage rebuild(void Function(LeadPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LeadPageBuilder toBuilder() => LeadPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LeadPage && items == other.items && page == other.page;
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
    return (newBuiltValueToStringHelper(r'LeadPage')
          ..add('items', items)
          ..add('page', page))
        .toString();
  }
}

class LeadPageBuilder implements Builder<LeadPage, LeadPageBuilder> {
  _$LeadPage? _$v;

  ListBuilder<LeadListItem>? _items;
  ListBuilder<LeadListItem> get items =>
      _$this._items ??= ListBuilder<LeadListItem>();
  set items(ListBuilder<LeadListItem>? items) => _$this._items = items;

  PageMetaBuilder? _page;
  PageMetaBuilder get page => _$this._page ??= PageMetaBuilder();
  set page(PageMetaBuilder? page) => _$this._page = page;

  LeadPageBuilder() {
    LeadPage._defaults(this);
  }

  LeadPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _page = $v.page.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LeadPage other) {
    _$v = other as _$LeadPage;
  }

  @override
  void update(void Function(LeadPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LeadPage build() => _build();

  _$LeadPage _build() {
    _$LeadPage _$result;
    try {
      _$result = _$v ?? _$LeadPage._(items: items.build(), page: page.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'page';
        page.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'LeadPage',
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
