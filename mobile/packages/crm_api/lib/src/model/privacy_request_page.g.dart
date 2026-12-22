// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_request_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyRequestPage extends PrivacyRequestPage {
  @override
  final BuiltList<PrivacyRequestResponse> items;
  @override
  final PageMeta page;

  factory _$PrivacyRequestPage([
    void Function(PrivacyRequestPageBuilder)? updates,
  ]) => (PrivacyRequestPageBuilder()..update(updates))._build();

  _$PrivacyRequestPage._({required this.items, required this.page}) : super._();
  @override
  PrivacyRequestPage rebuild(
    void Function(PrivacyRequestPageBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  PrivacyRequestPageBuilder toBuilder() =>
      PrivacyRequestPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyRequestPage &&
        items == other.items &&
        page == other.page;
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
    return (newBuiltValueToStringHelper(r'PrivacyRequestPage')
          ..add('items', items)
          ..add('page', page))
        .toString();
  }
}

class PrivacyRequestPageBuilder
    implements Builder<PrivacyRequestPage, PrivacyRequestPageBuilder> {
  _$PrivacyRequestPage? _$v;

  ListBuilder<PrivacyRequestResponse>? _items;
  ListBuilder<PrivacyRequestResponse> get items =>
      _$this._items ??= ListBuilder<PrivacyRequestResponse>();
  set items(ListBuilder<PrivacyRequestResponse>? items) =>
      _$this._items = items;

  PageMetaBuilder? _page;
  PageMetaBuilder get page => _$this._page ??= PageMetaBuilder();
  set page(PageMetaBuilder? page) => _$this._page = page;

  PrivacyRequestPageBuilder() {
    PrivacyRequestPage._defaults(this);
  }

  PrivacyRequestPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _page = $v.page.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyRequestPage other) {
    _$v = other as _$PrivacyRequestPage;
  }

  @override
  void update(void Function(PrivacyRequestPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyRequestPage build() => _build();

  _$PrivacyRequestPage _build() {
    _$PrivacyRequestPage _$result;
    try {
      _$result =
          _$v ??
          _$PrivacyRequestPage._(items: items.build(), page: page.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'page';
        page.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'PrivacyRequestPage',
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
