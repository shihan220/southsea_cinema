import 'package:southsea_cinema/models/movie.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class MovieRepository {
  Future<List<Movie>> loadMoviesFromAsset() async {
    final jsonText = await rootBundle.loadString(
      'assets/data/movies.json',
    );

    final List<dynamic> movieData = jsonDecode(jsonText);
    final List<Movie> movies = [];

    for (final data in movieData) {
      movies.add(Movie.fromJson(data));
    }

    return movies;
  }

  Future<List<Movie>> getMovies() async {
    final movies = await loadMoviesFromAsset();
    return movies;
  }

  Future<Movie?> getMovieById(String id) async {
    final movies = await getMovies();

    for (final movie in movies) {
      if (movie.id == id) {
        return movie;
      }
    }

    return null;
  }
}
