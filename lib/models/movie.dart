class Movie {
  final String id;
  final String title;
  final String synopsis;
  final String ageRating;
  final String runtime;
  final String screeningTime;
  final String venue;
  final double ticketPrice;
  final String imagePath;

  Movie({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.ageRating,
    required this.runtime,
    required this.screeningTime,
    this.venue = 'Southsea Cinema Room',
    required this.ticketPrice,
    required this.imagePath,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'],
      synopsis: json['synopsis'],
      ageRating: json['ageRating'],
      runtime: json['runtime'],
      screeningTime: json['screeningTime'],
      venue: json['venue'],
      ticketPrice: (json['ticketPrice'] as num).toDouble(),
      imagePath: json['imagePath'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'synopsis': synopsis,
      'ageRating': ageRating,
      'runtime': runtime,
      'screeningTime': screeningTime,
      'venue': venue,
      'ticketPrice': ticketPrice,
      'imagePath': imagePath,
    };
  }

  String get formattedPrice {
    return '£${ticketPrice.toStringAsFixed(2)}';
  }
}
