import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';

void main() {
  group('Movie model', () {
    test('fromJson reads every movie field', () {
      final json = {
        'id': 'test-movie',
        'title': 'Test Movie',
        'synopsis': 'A short description.',
        'ageRating': '12A',
        'runtime': '120 minutes',
        'screeningTime': 'Friday, 19:00',
        'venue': 'Screen 2',
        'ticketPrice': 7.50,
        'imagePath': 'assets/images/test_movie.jpg',
      };
      final movie = Movie.fromJson(json);

      expect(movie.id, 'test-movie');
      expect(movie.title, 'Test Movie');
      expect(movie.synopsis, 'A short description.');
      expect(movie.ageRating, '12A');
      expect(movie.runtime, '120 minutes');
      expect(movie.screeningTime, 'Friday, 19:00');
      expect(movie.venue, 'Screen 2');
      expect(movie.ticketPrice, 7.50);
      expect(movie.imagePath, 'assets/images/test_movie.jpg');
    });

    test('constructor stores movie details', () {
      final movie = Movie(
        id: 'test-movie',
        title: 'Test Movie',
        synopsis: 'A short description.',
        ageRating: '12A',
        runtime: '120 minutes',
        screeningTime: 'Friday, 19:00',
        ticketPrice: 7.50,
        imagePath: 'assets/images/test_movie.jpg',
      );

      expect(movie.id, 'test-movie');
      expect(movie.title, 'Test Movie');
      expect(movie.synopsis, 'A short description.');
      expect(movie.ageRating, '12A');
      expect(movie.runtime, '120 minutes');
      expect(movie.screeningTime, 'Friday, 19:00');
      expect(movie.venue, 'Southsea Cinema Room');
      expect(movie.ticketPrice, 7.50);
      expect(movie.imagePath, 'assets/images/test_movie.jpg');
    });

    test('fromJson accepts a whole-number price', () {
      final json = {
        'id': 'test-movie',
        'title': 'Test Movie',
        'synopsis': 'A short description.',
        'ageRating': '12A',
        'runtime': '120 minutes',
        'screeningTime': 'Friday, 19:00',
        'venue': 'Screen 2',
        'ticketPrice': 8,
        'imagePath': 'assets/images/test_movie.jpg',
      };

      final movie = Movie.fromJson(json);

      expect(movie.ticketPrice, 8.0);
      expect(movie.ticketPrice, isA<double>());
    });

    test('toJson writes every movie field', () {
      final movie = Movie(
        id: 'test-movie',
        title: 'Test Movie',
        synopsis: 'A short description.',
        ageRating: '12A',
        runtime: '120 minutes',
        screeningTime: 'Friday, 19:00',
        venue: 'Screen 2',
        ticketPrice: 7.50,
        imagePath: 'assets/images/test_movie.jpg',
      );

      final json = movie.toJson();

      expect(json['id'], 'test-movie');
      expect(json['title'], 'Test Movie');
      expect(json['synopsis'], 'A short description.');
      expect(json['ageRating'], '12A');
      expect(json['runtime'], '120 minutes');
      expect(json['screeningTime'], 'Friday, 19:00');
      expect(json['venue'], 'Screen 2');
      expect(json['ticketPrice'], 7.50);
      expect(json['imagePath'], 'assets/images/test_movie.jpg');
    });

    test('formattedPrice shows two decimal places for whole pounds', () {
      final movie = Movie(
        id: 'whole-pound-movie',
        title: 'Test Movie',
        synopsis: 'A short description.',
        ageRating: '12A',
        runtime: '120 minutes',
        screeningTime: 'Friday, 19:00',
        ticketPrice: 8.0,
        imagePath: 'assets/images/test_movie.jpg',
      );

      expect(movie.formattedPrice, '£8.00');
    });
    test('formattedPrice shows two decimal places for pence', () {
      final movie = Movie(
        id: 'pence-movie',
        title: 'Test Movie',
        synopsis: 'A short description.',
        ageRating: '12A',
        runtime: '120 minutes',
        screeningTime: 'Friday, 19:00',
        ticketPrice: 7.5,
        imagePath: 'assets/images/test_movie.jpg',
      );

      expect(movie.formattedPrice, '£7.50');
    });
  });
}
