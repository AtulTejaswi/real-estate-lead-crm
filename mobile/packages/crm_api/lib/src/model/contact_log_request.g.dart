// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_log_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ContactLogRequestChannelEnum _$contactLogRequestChannelEnum_CALL =
    const ContactLogRequestChannelEnum._('CALL');
const ContactLogRequestChannelEnum _$contactLogRequestChannelEnum_WHATSAPP =
    const ContactLogRequestChannelEnum._('WHATSAPP');
const ContactLogRequestChannelEnum _$contactLogRequestChannelEnum_MEETING =
    const ContactLogRequestChannelEnum._('MEETING');
const ContactLogRequestChannelEnum _$contactLogRequestChannelEnum_EMAIL =
    const ContactLogRequestChannelEnum._('EMAIL');

ContactLogRequestChannelEnum _$contactLogRequestChannelEnumValueOf(
  String name,
) {
  switch (name) {
    case 'CALL':
      return _$contactLogRequestChannelEnum_CALL;
    case 'WHATSAPP':
      return _$contactLogRequestChannelEnum_WHATSAPP;
    case 'MEETING':
      return _$contactLogRequestChannelEnum_MEETING;
    case 'EMAIL':
      return _$contactLogRequestChannelEnum_EMAIL;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ContactLogRequestChannelEnum>
_$contactLogRequestChannelEnumValues = BuiltSet<ContactLogRequestChannelEnum>(
  const <ContactLogRequestChannelEnum>[
    _$contactLogRequestChannelEnum_CALL,
    _$contactLogRequestChannelEnum_WHATSAPP,
    _$contactLogRequestChannelEnum_MEETING,
    _$contactLogRequestChannelEnum_EMAIL,
  ],
);

Serializer<ContactLogRequestChannelEnum>
_$contactLogRequestChannelEnumSerializer =
    _$ContactLogRequestChannelEnumSerializer();

class _$ContactLogRequestChannelEnumSerializer
    implements PrimitiveSerializer<ContactLogRequestChannelEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CALL': 'CALL',
    'WHATSAPP': 'WHATSAPP',
    'MEETING': 'MEETING',
    'EMAIL': 'EMAIL',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CALL': 'CALL',
    'WHATSAPP': 'WHATSAPP',
    'MEETING': 'MEETING',
    'EMAIL': 'EMAIL',
  };

  @override
  final Iterable<Type> types = const <Type>[ContactLogRequestChannelEnum];
  @override
  final String wireName = 'ContactLogRequestChannelEnum';

  @override
  Object serialize(
    Serializers serializers,
    ContactLogRequestChannelEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ContactLogRequestChannelEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ContactLogRequestChannelEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$ContactLogRequest extends ContactLogRequest {
  @override
  final ContactLogRequestChannelEnum channel;
  @override
  final String outcome;
  @override
  final String? note;
  @override
  final DateTime? occurredAt;

  factory _$ContactLogRequest([
    void Function(ContactLogRequestBuilder)? updates,
  ]) => (ContactLogRequestBuilder()..update(updates))._build();

  _$ContactLogRequest._({
    required this.channel,
    required this.outcome,
    this.note,
    this.occurredAt,
  }) : super._();
  @override
  ContactLogRequest rebuild(void Function(ContactLogRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ContactLogRequestBuilder toBuilder() =>
      ContactLogRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ContactLogRequest &&
        channel == other.channel &&
        outcome == other.outcome &&
        note == other.note &&
        occurredAt == other.occurredAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, channel.hashCode);
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ContactLogRequest')
          ..add('channel', channel)
          ..add('outcome', outcome)
          ..add('note', note)
          ..add('occurredAt', occurredAt))
        .toString();
  }
}

class ContactLogRequestBuilder
    implements Builder<ContactLogRequest, ContactLogRequestBuilder> {
  _$ContactLogRequest? _$v;

  ContactLogRequestChannelEnum? _channel;
  ContactLogRequestChannelEnum? get channel => _$this._channel;
  set channel(ContactLogRequestChannelEnum? channel) =>
      _$this._channel = channel;

  String? _outcome;
  String? get outcome => _$this._outcome;
  set outcome(String? outcome) => _$this._outcome = outcome;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ContactLogRequestBuilder() {
    ContactLogRequest._defaults(this);
  }

  ContactLogRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _channel = $v.channel;
      _outcome = $v.outcome;
      _note = $v.note;
      _occurredAt = $v.occurredAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ContactLogRequest other) {
    _$v = other as _$ContactLogRequest;
  }

  @override
  void update(void Function(ContactLogRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ContactLogRequest build() => _build();

  _$ContactLogRequest _build() {
    final _$result =
        _$v ??
        _$ContactLogRequest._(
          channel: BuiltValueNullFieldError.checkNotNull(
            channel,
            r'ContactLogRequest',
            'channel',
          ),
          outcome: BuiltValueNullFieldError.checkNotNull(
            outcome,
            r'ContactLogRequest',
            'outcome',
          ),
          note: note,
          occurredAt: occurredAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
