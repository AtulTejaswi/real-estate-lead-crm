// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NotificationPage extends NotificationPage {
  @override
  final BuiltList<NotificationResponse> items;
  @override
  final PageMeta page;

  factory _$NotificationPage([
    void Function(NotificationPageBuilder)? updates,
  ]) => (NotificationPageBuilder()..update(updates))._build();

  _$NotificationPage._({required this.items, required this.page}) : super._();
  @override
  NotificationPage rebuild(void Function(NotificationPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NotificationPageBuilder toBuilder() =>
      NotificationPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NotificationPage &&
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
    return (newBuiltValueToStringHelper(r'NotificationPage')
          ..add('items', items)
          ..add('page', page))
        .toString();
  }
}

class NotificationPageBuilder
    implements Builder<NotificationPage, NotificationPageBuilder> {
  _$NotificationPage? _$v;

  ListBuilder<NotificationResponse>? _items;
  ListBuilder<NotificationResponse> get items =>
      _$this._items ??= ListBuilder<NotificationResponse>();
  set items(ListBuilder<NotificationResponse>? items) => _$this._items = items;

  PageMetaBuilder? _page;
  PageMetaBuilder get page => _$this._page ??= PageMetaBuilder();
  set page(PageMetaBuilder? page) => _$this._page = page;

  NotificationPageBuilder() {
    NotificationPage._defaults(this);
  }

  NotificationPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _page = $v.page.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NotificationPage other) {
    _$v = other as _$NotificationPage;
  }

  @override
  void update(void Function(NotificationPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NotificationPage build() => _build();

  _$NotificationPage _build() {
    _$NotificationPage _$result;
    try {
      _$result =
          _$v ?? _$NotificationPage._(items: items.build(), page: page.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'page';
        page.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'NotificationPage',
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
