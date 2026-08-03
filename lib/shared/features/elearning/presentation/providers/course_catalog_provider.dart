import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/elearning/data/models/course_catalog_model.dart';

final courseCatalogProvider = FutureProvider<CourseCatalogModel>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));

  return CourseCatalogModel(
    categories: ['All', 'Science', 'Math', 'Language', 'Arts', 'Technology'],
    allCourses: [
      CatalogCourse(
        id: 'cat1',
        title: 'Introduction to Quantum Physics',
        instructor: 'Dr. Albert Einstein',
        category: 'Science',
        imageUrl: 'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=800&auto=format&fit=crop&q=60',
        rating: 4.8,
        totalReviews: 124,
        level: 'Intermediate',
        duration: '8 Weeks',
        isEnrolled: false,
      ),
      CatalogCourse(
        id: 'cat2',
        title: 'Creative Writing Masterclass',
        instructor: 'Margaret Atwood',
        category: 'Arts',
        imageUrl: 'https://images.unsplash.com/photo-1455390582262-044cdead27d8?w=800&auto=format&fit=crop&q=60',
        rating: 4.9,
        totalReviews: 312,
        level: 'Beginner',
        duration: '4 Weeks',
        isEnrolled: false,
      ),
      CatalogCourse(
        id: 'cat3',
        title: 'Advanced Mathematics 101',
        instructor: 'Dr. John Smith',
        category: 'Math',
        imageUrl: 'https://images.unsplash.com/photo-1509869175650-a1d97972541a?w=800&auto=format&fit=crop&q=60',
        rating: 4.5,
        totalReviews: 89,
        level: 'Advanced',
        duration: '12 Weeks',
        isEnrolled: true,
      ),
      CatalogCourse(
        id: 'cat4',
        title: 'Spanish for Beginners',
        instructor: 'Maria Garcia',
        category: 'Language',
        imageUrl: 'https://images.unsplash.com/photo-1563222378-0104693a7493?w=800&auto=format&fit=crop&q=60',
        rating: 4.7,
        totalReviews: 245,
        level: 'Beginner',
        duration: '6 Weeks',
        isEnrolled: false,
      ),
      CatalogCourse(
        id: 'cat5',
        title: 'Web Development Bootcamp',
        instructor: 'Sarah Connor',
        category: 'Technology',
        imageUrl: 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800&auto=format&fit=crop&q=60',
        rating: 4.9,
        totalReviews: 543,
        level: 'Intermediate',
        duration: '10 Weeks',
        isEnrolled: false,
      ),
    ],
  );
});
