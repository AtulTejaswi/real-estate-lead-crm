// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_visit_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SiteVisitPage extends SiteVisitPage {
  @override
  final BuiltList<SiteVisitResponse> items;
  @override
  final PageMeta page;

  factory _$SiteVisitPage([void Function(SiteVisitPageBuilder)? updates]) =>
      (SiteVisitPageBuilder()..update(updates))._build();

  _$SiteVisitPage._({required this.items, required this.page}) : super._();
  @override
  SiteVisitPage rebuild(void Function(SiteVisitPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SiteVisitPageBuilder toBuilder() => SiteVisitPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SiteVisitPage && items == other.items && page == other.page;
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
    return (newBuiltValueToStringHelper(r'SiteVisitPage')
          ..add('items', items)
          ..add('page', page))
        .toString();
  }
}

class SiteVisitPageBuilder
    implements Builder<SiteVisitPage, SiteVisitPageBuilder> {
  _$SiteVisitPage? _$v;

  ListBuilder<SiteVisitResponse>? _items;
  ListBuilder<SiteVisitResponse> get items =>
      _$this._items ??= ListBuilder<SiteVisitResponse>();
  set items(ListBuilder<SiteVisitResponse>? items) => _$this._items = items;

  PageMetaBuilder? _page;
  PageMetaBuilder get page => _$this._page ??= PageMetaBuilder();
  set page(PageMetaBuilder? page) => _$this._page = page;

  SiteVisitPageBuilder() {
    SiteVisitPage._defaults(this);
  }

  SiteVisitPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _page = $v.page.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SiteVisitPage other) {
    _$v = other as _$SiteVisitPage;
  }

  @override
  void update(void Function(SiteVisitPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SiteVisitPage build() => _build();

  _$SiteVisitPage _build() {
    _$SiteVisitPage _$result;
    try {
      _$result =
          _$v ?? _$SiteVisitPage._(items: items.build(), page: page.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'page';
        page.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'SiteVisitPage',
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
