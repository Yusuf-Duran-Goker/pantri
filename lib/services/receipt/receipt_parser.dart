import 'package:pantri/domain/models/pantry_item.dart';

// â”€â”€ Data models â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

/// A monetary amount detected in receipt OCR text.
class ParsedAmount {
  final double value;

  /// True when found adjacent to a total keyword (TOTAL, TOPLAM, SUMA, etc.)
  final bool isKeyword;

  const ParsedAmount({required this.value, required this.isKeyword});
}

/// A product line detected in receipt OCR text.
class ParsedLineItem {
  final String name;
  final double? price;
  final ItemLocation location;

  const ParsedLineItem({
    required this.name,
    this.price,
    required this.location,
  });
}

// â”€â”€ Service â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

/// Stateless parser for receipt OCR text.
///
/// Extracts total amounts and line-item products from raw Google ML Kit output.
/// All locale-specific patterns (TR, DE, UK, US, PL) are handled internally.
class ReceiptParser {
  const ReceiptParser();

  // â”€â”€ Public API â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  List<ParsedAmount> extractAmounts(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final keywordRe = RegExp(
      r'(genel\s*toplam|Ã¶denecek\s*toplam|Ã¶denecek\s*tutar|Ã¶d\.?\s*top|'
      r'Ã¶denecek|toplam\s*tutar|toplam|tutar|'
      r'kdv\s*dahil|vergi\s*dahil|net\s*tutar|tahsil\s*edilecek|'
      r'summe|gesamt|zu\s*zahlen|betrag|endbetrag|gesamtbetrag|'
      r'grand\s*total|total\s*due|amount\s*due|total\s*amount|net\s*total|'
      r'total|balance\s*due|balance|amount\s*paid|'
      r'razem|suma\s*pln|suma|do\s*zap)',
      caseSensitive: false,
      unicode: true,
    );

    final numRe = RegExp(
      r'[\*â‚¬Â£\$â‚º]?\d{1,3}(?:[.,]\d{3})+[.,]\d{1,2}'
      r'|[\*â‚¬Â£\$â‚º]?\d+[.,]\d{1,2}'
      r'|\d{2,6}',
    );

    double? parse(String s) {
      final c = s.replaceAll(RegExp(r'[^\d.,]'), '');
      if (c.isEmpty) return null;
      final di = c.lastIndexOf('.');
      final ci = c.lastIndexOf(',');
      final norm = di > ci
          ? c.replaceAll(',', '')
          : ci > di
              ? c.replaceAll('.', '').replaceAll(',', '.')
              : c;
      final v = double.tryParse(norm);
      return (v != null && v >= 0.01 && v <= 999999) ? v : null;
    }

    final results = <ParsedAmount>[];

    // Pass 1: keyword-adjacent lines (look-ahead 6 lines)
    for (int i = 0; i < lines.length; i++) {
      if (keywordRe.hasMatch(lines[i])) {
        for (int j = i; j < lines.length && j < i + 6; j++) {
          final nums = numRe
              .allMatches(lines[j])
              .map((m) => parse(m.group(0)!))
              .whereType<double>()
              .toList();
          if (nums.isNotEmpty) {
            results.add(ParsedAmount(value: nums.last, isKeyword: true));
            break;
          }
        }
      }
    }

    // Pass 2: always supplement with every decimal value in the document so
    // the correct total is visible even when keyword detection fails
    // (e.g. rotated / sideways receipt photo that scrambles line order).
    final keywordValues = results.map((a) => a.value).toSet();
    for (final line in lines) {
      for (final m in numRe.allMatches(line)) {
        final raw = m.group(0)!;
        if (!raw.contains('.') && !raw.contains(',')) continue;
        final v = parse(raw);
        if (v != null && v >= 0.5 && !keywordValues.contains(v)) {
          results.add(ParsedAmount(value: v, isKeyword: false));
          keywordValues.add(v);
        }
      }
    }

    // Deduplicate and sort: keyword amounts first, then all others largeâ†’small
    final seen = <double>{};
    final unique = results.where((a) => seen.add(a.value)).toList();
    unique.sort((a, b) => b.value.compareTo(a.value));

    final keywords = unique.where((a) => a.isKeyword).toList();
    final others = unique.where((a) => !a.isKeyword).take(5).toList();
    return [...keywords, ...others];
  }

  List<ParsedLineItem> extractLineItems(String text) {
    final skipRe = RegExp(
      r'(genel\s*toplam|Ã¶denecek\s*(toplam|tutar)|Ã¶d\.?\s*top|toplam\s*tutar|'
      r'toplam|tutar|kdv|topkdv|vergi\s*dahil|vergi|indirim|puan|'
      r'ara\s*top|ara\s*toplam|nakit|para\s*Ã¼stÃ¼|Ã¼stÃ¼|teÅŸekkÃ¼r|'
      r'kazanc|karÅŸÄ±lÄ±ÄŸ|kredi\s*kart|yapÄ±\s*kred|yapikred|provizyon|'
      r'irsaliye|mersis|tescilli|imza\b|belge\s*no|ettn|rrn\b|'
      r'bilgi\s*fi|e-arsiv|mÃ¼ÅŸteri|musteri|tckn|poÅŸet|poset|'
      r'\d[.,]\d{1,2}\s*-\s*[dD]\b|'
      r'summe|gesamt|zu\s*zahlen|mwst|ust\.|steuer|rabatt|pfand|rÃ¼ckgeld|'
      r'wechselgeld|gegeben|brutto|netto|danke|'
      r'grand\s*total|total\s*due|amount\s*due|amount\s*paid|total|'
      r'tax|discount|savings|cash|change|subtotal|balance|'
      r'you\s*saved|points|loyalty|rewards|thank\s*you|'
      r'razem|suma|do\s*zap|opust|bon\s*[-â€“]|karta|visa|'
      r'nip|paragon|fiskalny|rozliczenie|nr\s*trans|'
      r'receipt|tel:|www\.|http|@)',
      caseSensitive: false,
      unicode: true,
    );

    // Matches any decimal number with optional non-digit prefix (*, â‚¬, Â£, +, Â·, etc.)
    final numRe = RegExp(
      r'[^\d\s]?\d{1,3}(?:[.,]\d{3})*[.,]\d{1,2}|[^\d\s]?\d+[.,]\d{1,2}',
    );

    // Matches a line that ends with a price
    final lineEndRe = RegExp(
      r'^(.+?)\s+([^\d\s]?\d{1,3}(?:[.,]\d{3})*[.,]\d{1,2}|[^\d\s]?\d+[.,]\d{1,2})'
      r'[^\d\s]?[A-Ea-e]?\s*$',
    );

    // Matches a line that is ONLY a price (Strategy 3 â€” adjacent pairing)
    final priceOnlyRe = RegExp(
      r'^[^\d\s]{0,2}\d{1,3}(?:[.,]\d{3})*[.,]\d{1,2}[^\d\s]{0,3}\s*$'
      r'|^[^\d\s]{0,2}\d+[.,]\d{1,2}[^\d\s]{0,3}\s*$',
    );

    final twoSpaceSplit = RegExp(r'\s{2,}');
    final letterOnlyRe = RegExp(
      r'[^a-zA-ZÄŸÃ¼ÅŸÄ±Ã¶Ã§ÄÃœÅÄ°Ã–Ã‡Ã¤Ã¶Ã¼Ã„Ã–ÃœÄ…Ä™Ä‡Ã³Å‚Å›ÅºÅ¼Å„Ä„Ä˜Ä†Ã“ÅÅšÅ¹Å»Åƒ]',
    );

    final lines = text.split('\n').map((l) => l.trim()).toList();
    final results = <ParsedLineItem>[];
    final seen = <String>{};
    String? pendingName;

    for (final line in lines) {
      if (line.length < 5) continue;

      if (skipRe.hasMatch(line)) {
        pendingName = null;
        continue;
      }

      String? name;
      double? price;

      // Strategy 1: first 2+ space gap separates name from price column (TR/DE/PL)
      if (twoSpaceSplit.hasMatch(line)) {
        final split = twoSpaceSplit.firstMatch(line)!;
        final rawName = _cleanName(line.substring(0, split.start));
        final rest = line.substring(split.start);
        final nums = numRe.allMatches(rest).toList();
        if (rawName.length >= 2 && nums.isNotEmpty) {
          name = _toTitleCase(rawName);
          price = _parsePrice(nums.last.group(0)!);
        }
      }

      // Strategy 2: line ends with a price (UK/US single-space, A101 *price)
      if (name == null) {
        final m = lineEndRe.firstMatch(line);
        if (m != null) {
          final rawName = _cleanName(m.group(1)!.trim());
          if (rawName.length >= 2) {
            name = _toTitleCase(rawName);
            price = _parsePrice(m.group(2)!);
          }
        }
      }

      // Strategy 3: price-only line paired with the preceding name-only line.
      // Handles column-based OCR where name and price end up on separate lines.
      if (name == null) {
        if (priceOnlyRe.hasMatch(line) && pendingName != null) {
          name = pendingName;
          price = _parsePrice(line.trim());
          pendingName = null;
        } else {
          final cleaned = _cleanName(line);
          if (cleaned.replaceAll(letterOnlyRe, '').length >= 3) {
            pendingName = _toTitleCase(cleaned);
          }
        }
      } else {
        pendingName = null;
      }

      if (name == null || name.length < 2) continue;
      if (RegExp(r'^\d+$').hasMatch(name)) continue;
      if (RegExp(r'^[^\d\s]?\d+[.,]\d{1,2}$').hasMatch(name)) continue;
      if (RegExp(r'^[\d\s.,â‚¬Â£\$â‚º\*xXÃ—Ã·/()]+$').hasMatch(name)) continue;
      if (name.replaceAll(letterOnlyRe, '').length < 2) continue;
      if (seen.contains(name.toLowerCase())) continue;
      if (price != null && price < 0.01) continue;

      seen.add(name.toLowerCase());
      results.add(ParsedLineItem(
        name: name,
        price: price,
        location: _guessLocation(name),
      ));
    }

    return results.take(30).toList();
  }

  // â”€â”€ Private helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  ItemLocation _guessLocation(String name) {
    final lower = name.toLowerCase();

    if (RegExp(
      r'dondur|donmuÅŸ|frozen|dondurma|ice\s*crea|buz|'
      r'tiefkÃ¼hl|gefroren|eis\b|gefrier|'
      r'surgelÃ©|congelÃ©|'
      r'mroÅ¼on|lody',
      caseSensitive: false,
      unicode: true,
    ).hasMatch(lower)) { return ItemLocation.freezer; }

    if (RegExp(
      r'sÃ¼t|yoÄŸurt|peynir|tereyaÄŸ|margarin|yumurta|tavuk|balÄ±k|sosis|'
      r'salam|sucuk|krema|ayran|kefir|labne|meyve\s*suyu|'
      r'milk|yogurt|cheese|butter|egg\b|chicken|beef|fish|juice|cream|'
      r'salami|sausage|ham\b|turkey|shrimp|salmon|fresh|'
      r'milch|joghurt|kÃ¤se|butter\b|ei\b|eier|hÃ¤hnchen|fleisch|fisch|'
      r'sahne|quark|frisch|'
      r'mleko|jogurt|ser\b|masÅ‚o|jajk|kurczak|ryba|Å›miet|nabia|'
      r'skrzydeÅ‚k|skrzydletk|skrzydelek|skrzydet|'
      r'poledw|polÄ™dw|karbonada|karbonata|karkÃ³wk|'
      r'szynka|kieÅ‚bas|wÄ™dlin|parÃ³wk|boczek|schab|wieprzow|woÅ‚owin',
      caseSensitive: false,
      unicode: true,
    ).hasMatch(lower)) { return ItemLocation.fridge; }

    return ItemLocation.pantry;
  }

  double? _parsePrice(String s) {
    final c = s.replaceAll(RegExp(r'[^\d.,]'), '');
    if (c.isEmpty) return null;
    final di = c.lastIndexOf('.');
    final ci = c.lastIndexOf(',');
    final norm = di > ci
        ? c.replaceAll(',', '')
        : ci > di
            ? c.replaceAll('.', '').replaceAll(',', '.')
            : c;
    final v = double.tryParse(norm);
    return (v != null && v >= 0.01 && v <= 99999) ? v : null;
  }

  String _cleanName(String raw) => raw
      .replaceFirst(RegExp(r'\s+[A-Ea-e]$'), '')
      .replaceFirst(RegExp(r'^[\*\d]+\s*[xXÃ—]?\s*'), '')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trim();

  String _toTitleCase(String s) {
    if (s.isEmpty || s != s.toUpperCase()) return s;
    return s.split(' ').map((w) {
      if (w.isEmpty) return w;
      return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
    }).join(' ');
  }
}
