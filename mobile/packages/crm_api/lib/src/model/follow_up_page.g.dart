// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_up_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FollowUpPage extends FollowUpPage {
  @override
  final BuiltList<FollowUpResponse> items;
  @override
  final PageMeta page;

  factory _$FollowUpPage([void Function(FollowUpPageBuilder)? updates]) =>
      (FollowUpPageBuilder()..update(updates))._build();

  _$FollowUpPage._({required this.items, required this.page}) : super._();
  @override
  FollowUpPage rebuild(void Function(FollowUpPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FollowUpPageBuilder toBuilder() => FollowUpPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FollowUpPage && items == other.items && page == other.page;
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
    return (newBuiltValueToStringHelper(r'FollowUpPage')
          ..add('items', items)
          ..add('page', page))
        .toString();
  }
}

class FollowUpPageBuilder
    implements Builder<FollowUpPage, FollowUpPageBuilder> {
  _$FollowUpPage? _$v;

  ListBuilder<FollowUpResponse>? _items;
  ListBuilder<FollowUpResponse> get items =>
      _$this._items ??= ListBuilder<FollowUpResponse>();
  set items(ListBuilder<FollowUpResponse>? items) => _$this._items = items;

  PageMetaBuilder? _page;
  PageMetaBuilder get page => _$this._page ??= PageMetaBuilder();
  set page(PageMetaBuilder? page) => _$this._page = page;

  FollowUpPageBuilder() {
    FollowUpPage._defaults(this);
  }

  FollowUpPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _page = $v.page.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FollowUpPage other) {
    _$v = other as _$FollowUpPage;
  }

  @override
  void update(void Function(FollowUpPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FollowUpPage build() => _build();

  _$FollowUpPage _build() {
    _$FollowUpPage _$result;
    try {
      _$result =
          _$v ?? _$FollowUpPage._(items: items.build(), page: page.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'page';
        page.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'FollowUpPage',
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
