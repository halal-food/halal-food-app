/// Уровень доверия к халяль-статусу заведения.
enum HalalTrust {
  /// Есть действующий халяль-сертификат.
  certified,

  /// Сертификата нет (или он истёк), но заведение проверила команда.
  teamVerified,

  /// Халяль-статус не подтверждён.
  unverified,
}

/// Халяль-сертификат заведения.
class HalalCertificate {
  final String issuer;
  final String number;
  final DateTime? validUntil;

  /// Фото сертификата: путь в assets или ссылка.
  final String image;

  const HalalCertificate({
    required this.issuer,
    this.number = '',
    this.validUntil,
    this.image = '',
  });

  /// Срок действия закончился. Без указанной даты сертификат считается действующим.
  bool get isExpired {
    final until = validUntil;
    if (until == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return until.isBefore(today);
  }

  factory HalalCertificate.fromJson(Map<String, dynamic> json) {
    return HalalCertificate(
      issuer: (json['issuer'] as String?) ?? '',
      number: (json['number'] as String?) ?? '',
      validUntil: DateTime.tryParse((json['validUntil'] as String?) ?? ''),
      image: (json['image'] as String?) ?? '',
    );
  }
}

/// Отзыв о заведении.
class PlaceReview {
  final String author;

  /// Оценка от 1 до 5.
  final int rating;

  final String text;

  final DateTime? date;

  const PlaceReview({
    required this.author,
    required this.rating,
    this.text = '',
    this.date,
  });

  factory PlaceReview.fromJson(Map<String, dynamic> json) {
    return PlaceReview(
      author: (json['author'] as String?) ?? 'Гость',
      rating: ((json['rating'] as num?)?.toInt() ?? 5).clamp(1, 5),
      text: (json['text'] as String?) ?? '',
      date: DateTime.tryParse((json['date'] as String?) ?? ''),
    );
  }
}

/// Дата в формате 31.12.2026.
String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}