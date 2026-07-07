/// Helpers pour lire les champs JSON Supabase/PostgREST
/// (compatible camelCase Prisma et snake_case PostgreSQL).
class JsonHelpers {
  static dynamic _value(Map<String, dynamic> json, String camel, String snake) {
    return json.containsKey(camel) ? json[camel] : json[snake];
  }

  static String reqString(Map<String, dynamic> json, String camel, String snake) {
    final value = _value(json, camel, snake);
    if (value == null) {
      throw FormatException('Champ obligatoire manquant: $camel / $snake');
    }
    return value.toString();
  }

  static String? optString(Map<String, dynamic> json, String camel, String snake) {
    final value = _value(json, camel, snake);
    return value?.toString();
  }

  static double reqDouble(Map<String, dynamic> json, String camel, String snake) {
    final value = _value(json, camel, snake);
    if (value == null) {
      throw FormatException('Champ obligatoire manquant: $camel / $snake');
    }
    return (value as num).toDouble();
  }

  static DateTime reqDateTime(Map<String, dynamic> json, String camel, String snake) {
    return DateTime.parse(reqString(json, camel, snake));
  }
}
