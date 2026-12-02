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

  List<Movie> getMovies() {
    return [
      Movie(
        id: 'amazing-spider-man',
        title: 'The Amazing Spider-Man',
        synopsis: 'Peter Parker becomes Spider-Man and battles the Lizard '
            'while uncovering the truth about his parents.',
        ageRating: '12A',
        runtime: '136 minutes',
        screeningTime: 'Thursday 22 Oct 2026, 18:00',
        ticketPrice: 7.50,
        imagePath: 'assets/images/amazing_spider_man.jpeg',
      ),
      Movie(
        id: 'venom-the-last-dance',
        title: 'Venom: The Last Dance',
        synopsis: 'Eddie and Venom go on the run as they are hunted '
            'by enemies from both of their worlds.',
        ageRating: '15',
        runtime: '109 minutes',
        screeningTime: 'Friday 23 Oct 2026, 19:00',
        ticketPrice: 7.50,
        imagePath: 'assets/images/venom_the_last_dance.jpeg',
      ),
    ];
  }

  Movie? getMovieById(String id) {
    final movies = getMovies();

    for (final movie in movies) {
      if (movie.id == id) {
        return movie;
      }
    }

    return null;
  }
}
