import 'package:flutter_test/flutter_test.dart';
import 'package:sita_travels/main.dart';

void main() {
  test('accepts Sita Travels HTTPS only', () {
    expect(firstParty(Uri.parse('https://sitatravels.com/')), isTrue);
    expect(firstParty(Uri.parse('https://www.sitatravels.com/')), isTrue);
    expect(firstParty(Uri.parse('http://sitatravels.com/')), isFalse);
    expect(firstParty(Uri.parse('https://example.com/')), isFalse);
  });
}
