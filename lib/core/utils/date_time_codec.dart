class DateTimeCodec {
  static String encode(DateTime value) => value.toUtc().toIso8601String();

  static DateTime decode(String value) => DateTime.parse(value).toLocal();
}
