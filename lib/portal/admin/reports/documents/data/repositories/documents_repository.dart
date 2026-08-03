import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/network/api_client.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/portal/admin/reports/documents/data/models/document_model.dart';

final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return DocumentsRepository(dio);
});

class DocumentsRepository {
  final Dio _dio;

  DocumentsRepository(this._dio);

  Future<List<DocumentModel>> getDocuments({
    String? category,
    bool includeArchived = false,
  }) async {
    try {
      final response = await _dio.get('/documents', queryParameters: {
        if (category != null && category != 'All Documents') 'category': category,
        'includeArchived': includeArchived,
      });
      return (response.data as List)
          .map((e) => DocumentModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<DocumentModel> uploadDocument({
    required String name,
    required String category,
    required String studentId,
    required String mimeType,
    required int fileSizeBytes,
  }) async {
    try {
      final response = await _dio.post('/documents/upload', data: {
        'name': name,
        'category': category,
        'studentId': studentId,
        'mimeType': mimeType,
        'fileSizeBytes': fileSizeBytes,
      });
      return DocumentModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> deleteDocument(String id) async {
    try {
      await _dio.delete('/documents/$id');
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> archiveDocument(String id) async {
    try {
      await _dio.patch('/documents/$id/archive');
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
