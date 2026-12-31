import '../network/api_exception.dart';

String readString(Object? value, [String fallback = '']) {
  return value == null ? fallback : value.toString();
}

String? readStringOrNull(Object? value) {
  final text = value?.toString();
  return (text == null || text.isEmpty) ? null : text;
}

int readInt(Object? value, [int fallback = 0]) {
  return switch (value) {
    int number => number,
    num number => number.round(),
    String text => num.tryParse(text)?.round() ?? fallback,
    _ => fallback,
  };
}

int? readIntOrNull(Object? value) => value == null ? null : readInt(value);

double readDouble(Object? value, [double fallback = 0]) {
  return switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text) ?? fallback,
    _ => fallback,
  };
}

bool readBool(Object? value, [bool fallback = false]) {
  return switch (value) {
    bool flag => flag,
    'true' => true,
    'false' => false,
    num number => number != 0,
    _ => fallback,
  };
}

DateTime? readDateTime(Object? value) {
  return value is String ? DateTime.tryParse(value) : null;
}

List<String> readStringList(Object? value) {
  return value is List ? value.map((item) => item.toString()).toList() : const [];
}

List<Map<String, dynamic>> readMapList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Map<dynamic, dynamic>>().map(Map<String, dynamic>.from).toList();
}

Map<String, dynamic> requireMap(Object? body) {
  if (body is Map) return Map<String, dynamic>.from(body);
  throw ApiException.invalidFormat();
}

List<Map<String, dynamic>> requireMapList(Object? body) {
  if (body is List) return readMapList(body);
  throw ApiException.invalidFormat();
}
