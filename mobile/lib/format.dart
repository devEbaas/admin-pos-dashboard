typedef Json = Map<String, dynamic>;

Json asJson(dynamic value) {
  if (value is Json) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<Json> asList(dynamic value) {
  if (value is! List) return [];
  return value.map(asJson).toList();
}

String text(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  final raw = value.toString();
  return raw.isEmpty ? fallback : raw;
}

String fmtCount(dynamic value) {
  if (value == null) return '—';
  return value.toString();
}

int? sumKnown(Iterable<dynamic> values) {
  final nums = values.whereType<num>().toList();
  if (nums.isEmpty) return null;
  return nums.fold<int>(0, (sum, n) => sum + n.toInt());
}

String relativeTime(dynamic dateString) {
  final date = _parse(dateString);
  if (date == null) return 'nunca';
  final minutes = DateTime.now().difference(date).inMinutes;
  if (minutes < 1) return 'hace un momento';
  if (minutes < 60) return 'hace $minutes min';
  final hours = minutes ~/ 60;
  if (hours < 24) return 'hace $hours h';
  return 'hace ${hours ~/ 24} d';
}

String formatDateTime(dynamic dateString) {
  final date = _parse(dateString);
  if (date == null) return '—';
  const months = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} ${date.year}, $hh:$mm';
}

String formatCountdown(DateTime expiresAt) {
  final seconds = expiresAt.difference(DateTime.now()).inSeconds;
  if (seconds <= 0) return 'expirado';
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  final mm = minutes.toString().padLeft(hours > 0 ? 2 : 1, '0');
  final ss = secs.toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
}

DateTime? _parse(dynamic dateString) {
  if (dateString == null || dateString.toString().isEmpty) return null;
  return DateTime.tryParse(dateString.toString())?.toLocal();
}

String slugify(String value) {
  const accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
    'à': 'a',
    'è': 'e',
    'ì': 'i',
    'ò': 'o',
    'ù': 'u',
  };
  final buffer = StringBuffer();
  for (final char in value.toLowerCase().split('')) {
    buffer.write(accents[char] ?? char);
  }
  return buffer
      .toString()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

class ContactLink {
  const ContactLink(this.label, this.href);
  final String label;
  final String? href;

  static ContactLink? parse(dynamic contact) {
    final label = text(contact).trim();
    if (label.isEmpty) return null;
    if (label.contains('@')) {
      final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(label);
      return ContactLink(label, ok ? 'mailto:$label' : null);
    }
    if (RegExp(r'^[\d\s+\-.()]+$').hasMatch(label)) {
      final digits = label.replaceAll(RegExp(r'\D'), '');
      final whatsapp = _whatsapp(digits, label.startsWith('+'));
      if (whatsapp != null) {
        return ContactLink(label, 'https://wa.me/$whatsapp');
      }
    }
    return ContactLink(label, null);
  }
}

String? _whatsapp(String digits, bool hasPlus) {
  if (digits.length < 10 || digits.length > 15) return null;
  if (digits.length == 10 && !hasPlus) return '52$digits';
  return digits;
}

String shortId(dynamic id) {
  final raw = text(id);
  if (raw.length <= 8) return raw;
  return raw.substring(0, 8);
}

String activeLabel(Json app) {
  final sections = asListOfStrings(app['sections']);
  return sections.contains('comanda-businesses')
      ? 'Cajas activas'
      : 'Licencias activas';
}

List<String> asListOfStrings(dynamic value) {
  if (value is! List) return [];
  return value.map((item) => item.toString()).toList();
}
