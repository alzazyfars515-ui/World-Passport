class Country {
  final Map<String, dynamic> data;
  Country(this.data);

  factory Country.fromJson(Map<String, dynamic> json) => Country(json);
  String get code => (data['alpha2Code'] ?? '').toString();
  String get name => text('name');
  String get capital => text('capital');
  String get region => text('region');
  String get flag =>
      (data['flags'] is Map ? data['flags']['png'] : null)?.toString() ?? '';
  String text(String key) {
    final value = data[key];
    return value == null || value.toString().isEmpty
        ? 'Unknown'
        : value.toString();
  }

  String names(String key) {
    final value = data[key];
    if (value is! List || value.isEmpty) return 'Unknown';
    return value
        .map((e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
        .where((e) => e.isNotEmpty)
        .join(', ');
  }
}
