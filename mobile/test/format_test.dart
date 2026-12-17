import 'package:admin_pos_mobile/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('slugify quita acentos y espacios', () {
    expect(slugify('Café La Esquina'), 'cafe-la-esquina');
  });

  test('relativeTime sin fecha', () {
    expect(relativeTime(null), 'nunca');
    expect(relativeTime(''), 'nunca');
  });

  test('sumKnown ignora null y suma números', () {
    expect(sumKnown([null, 2, 3]), 5);
    expect(sumKnown([null]), null);
  });

  test('contacto de correo, teléfono de México y texto', () {
    expect(
      ContactLink.parse('admin@absolutepos.com')?.href,
      'mailto:admin@absolutepos.com',
    );
    expect(
      ContactLink.parse('55 1234 5678')?.href,
      'https://wa.me/525512345678',
    );
    expect(ContactLink.parse('hola')?.href, isNull);
    expect(ContactLink.parse(null), isNull);
  });

  test('fmtCount distingue null de cero', () {
    expect(fmtCount(null), '—');
    expect(fmtCount(0), '0');
  });
}
