import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('MovieRepository', () {
    test('loadMoviesFromAsset reads both films', () async {
      final repository = MovieRepository();

      final movies = await repository.loadMoviesFromAsset();

      expect(movies.length, 2);
      expect(movies[0].id, 'amazing-spider-man');
      expect(movies[0].title, 'The Amazing Spider-Man');
      expect(movies[1].id, 'venom-the-last-dance');
      expect(movies[1].title, 'Venom: The Last Dance');
    });
    test('getMovies returns our two films', () async {
      final repository = MovieRepository();
      final movies = await repository.getMovies();

      expect(movies.length, 2);
      expect(movies[0].id, 'amazing-spider-man');
      expect(movies[0].title, 'The Amazing Spider-Man');
      expect(movies[1].id, 'venom-the-last-dance');
      expect(movies[1].title, 'Venom: The Last Dance');
    });

    test('getMovieById finds an existing movie', () async {
      final repository = MovieRepository();
      final movie = await repository.getMovieById('amazing-spider-man');

      expect(movie, isNotNull);
      expect(movie?.id, 'amazing-spider-man');
      expect(movie?.title, 'The Amazing Spider-Man');
    });

    test('getMovieById returns null for a missing ID', () async {
      final repository = MovieRepository();
      final movie = await repository.getMovieById('missing-movie');

      expect(movie, isNull);
    }); // closes the last test
  }); // closes the group
} // closes main
