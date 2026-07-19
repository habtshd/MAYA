class BookModel {
  final String id;
  final String title;
  final String subtitle;
  final String author;
  final List<String> coAuthors;
  final String publisher;
  final String publicationDate;
  final String edition;
  final String language;
  final String isbn13;
  final List<String> subjects;
  final List<String> categories;
  final String readingLevel;
  final String gradeLevel;
  final String callNumber;
  final String coverImageUrl;
  final bool hasDigitalResource;
  final String digitalResourceUrl;

  BookModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.author,
    this.coAuthors = const [],
    required this.publisher,
    required this.publicationDate,
    required this.edition,
    required this.language,
    required this.isbn13,
    required this.subjects,
    required this.categories,
    required this.readingLevel,
    required this.gradeLevel,
    required this.callNumber,
    required this.coverImageUrl,
    this.hasDigitalResource = false,
    this.digitalResourceUrl = '',
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      author: json['author'] as String,
      coAuthors: List<String>.from(json['coAuthors'] ?? []),
      publisher: json['publisher'] as String? ?? '',
      publicationDate: json['publicationDate'] as String? ?? '',
      edition: json['edition'] as String? ?? '',
      language: json['language'] as String? ?? '',
      isbn13: json['isbn13'] as String? ?? '',
      subjects: List<String>.from(json['subjects'] ?? []),
      categories: List<String>.from(json['categories'] ?? []),
      readingLevel: json['readingLevel'] as String? ?? '',
      gradeLevel: json['gradeLevel'] as String? ?? '',
      callNumber: json['callNumber'] as String? ?? '',
      coverImageUrl: json['coverImageUrl'] as String? ?? '',
      hasDigitalResource: json['hasDigitalResource'] as bool? ?? false,
      digitalResourceUrl: json['digitalResourceUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'author': author,
      'coAuthors': coAuthors,
      'publisher': publisher,
      'publicationDate': publicationDate,
      'edition': edition,
      'language': language,
      'isbn13': isbn13,
      'subjects': subjects,
      'categories': categories,
      'readingLevel': readingLevel,
      'gradeLevel': gradeLevel,
      'callNumber': callNumber,
      'coverImageUrl': coverImageUrl,
      'hasDigitalResource': hasDigitalResource,
      'digitalResourceUrl': digitalResourceUrl,
    };
  }
}
