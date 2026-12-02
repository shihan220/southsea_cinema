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

  String get formattedPrice {
    return '£${ticketPrice.toStringAsFixed(2)}';
  }
}
