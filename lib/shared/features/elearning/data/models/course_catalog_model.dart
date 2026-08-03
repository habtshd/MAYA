class CourseCatalogModel {
  final List<CatalogCourse> allCourses;
  final List<String> categories;

  CourseCatalogModel({
    required this.allCourses,
    required this.categories,
  });
}

class CatalogCourse {
  final String id;
  final String title;
  final String instructor;
  final String category;
  final String imageUrl;
  final double rating;
  final int totalReviews;
  final String level; // e.g. "Beginner", "Intermediate"
  final String duration;
  final bool isEnrolled;

  CatalogCourse({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.totalReviews,
    required this.level,
    required this.duration,
    required this.isEnrolled,
  });
}
