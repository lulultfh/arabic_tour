import 'dart:async';
import 'dart:convert';
import 'dart:io';

class CurrencyRates {
  final double usd;
  final double sar;

  const CurrencyRates({required this.usd, required this.sar});
}

class LocalizationHelperService {
  static CurrencyRates? _cachedRates;
  static DateTime? _lastFetched;

  static Future<String> translateFromId(String text, String targetLang) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'id',
        'tl': targetLang,
        'dt': 't',
        'q': trimmed,
      });

      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final decoded = jsonDecode(body) as List<dynamic>;
        final sentences = decoded[0] as List<dynamic>;
        final translated = sentences.map((s) => s[0].toString()).join();
        if (translated.isNotEmpty) return translated;
      }
    } catch (_) {} finally {
      client.close();
    }
    return trimmed;
  }

  static Future<CurrencyRates> getIdrRates() async {
    if (_cachedRates != null &&
        _lastFetched != null &&
        DateTime.now().difference(_lastFetched!).inHours < 6) {
      return _cachedRates!;
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.parse('https://open.er-api.com/v6/latest/IDR');
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final rates = data['rates'] as Map<String, dynamic>;
        _cachedRates = CurrencyRates(
          usd: (rates['USD'] as num).toDouble(),
          sar: (rates['SAR'] as num).toDouble(),
        );
        _lastFetched = DateTime.now();
        return _cachedRates!;
      }
    } catch (_) {} finally {
      client.close();
    }

    return const CurrencyRates(usd: 0.000062, sar: 0.00023);
  }

  static Future<String> formatTicketPrice(double idrAmount) async {
    if (idrAmount <= 0) return 'Gratis / Free';
    final rates = await getIdrRates();
    final usd = (idrAmount * rates.usd).toStringAsFixed(2);
    final sar = (idrAmount * rates.sar).toStringAsFixed(1);
    return 'IDR ${idrAmount.toStringAsFixed(0)} (~\$$usd / $sar SAR)';
  }
}