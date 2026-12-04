import 'dart:convert';
import 'package:http/http.dart' as http;

class Country {
  final String name;
  final String dialCode;
  final String flag;

  const Country(this.name, this.dialCode, this.flag);
}

class CountryService {
  static List<Country>? _cache;

  static const List<Country> fallbackCountries = [
    Country('Indonesia', '+62', '🇮🇩'),
    Country('Malaysia', '+60', '🇲🇾'),
    Country('Singapore', '+65', '🇸🇬'),
    Country('Saudi Arabia', '+966', '🇸🇦'),
    Country('United Arab Emirates', '+971', '🇦🇪'),
    Country('Egypt', '+20', '🇪🇬'),
    Country('United States', '+1', '🇺🇸'),
    Country('United Kingdom', '+44', '🇬🇧'),
  ];

  static Future<List<Country>> fetch() async {
    if (_cache != null) return _cache!;

    try {
      final res = await http
          .get(Uri.parse(
              'https://restcountries.com/v3.1/all?fields=name,idd,flag'))
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) throw Exception('Status ${res.statusCode}');

      final List data = jsonDecode(res.body);
      final list = <Country>[];

      for (final j in data) {
        final root = (j['idd']?['root'] as String?) ?? '';
        if (root.isEmpty) continue; 

        final suffixes =
            ((j['idd']?['suffixes'] as List?) ?? []).cast<String>();
        final dial = suffixes.length == 1 ? '$root${suffixes.first}' : root;

        list.add(Country(
          j['name']['common'] as String,
          dial,
          (j['flag'] as String?) ?? '',
        ));
      }

      if (list.isEmpty) throw Exception('Empty list');

      list.sort((a, b) => a.name.compareTo(b.name));

      final idIndex = list.indexWhere((c) => c.name == 'Indonesia');
      if (idIndex > 0) list.insert(0, list.removeAt(idIndex));

      _cache = list;
      return list;
    } catch (_) {
      return fallbackCountries;
    }
  }
}