import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses into three people', () {
    final body = File('test/fixtures/people.json').readAsStringSync();
    final json = jsonDecode(body) as Map<String, dynamic>;

    final page = PeoplePage.fromJson(json);

    expect(page.people.length, 3);
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
    expect(page.people.first.longitude, isA<double>());
  });

  test('numeric postcode and null id.value do not crash', () {
    final json = {
      'login': {'uuid': 'abc-123'},
      'name': {'first': 'Test', 'last': 'User'},
      'email': 'test@example.com',
      'phone': '123-456',
      'location': {
        'city': 'Tashkent',
        'country': 'Uzbekistan',
        'postcode': 12345, // a number, not a string
        'coordinates': {'latitude': '41.3', 'longitude': '69.2'},
      },
      'nat': 'UZ',
      'dob': {'date': '1990-05-17T10:00:00.000Z', 'age': 35},
      'picture': {'thumbnail': 't.jpg', 'large': 'l.jpg'},
      'id': {'name': 'NINO', 'value': null}, // null id
    };

    final person = Person.fromJson(json);

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
  });
}