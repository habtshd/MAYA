import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';

final featureServiceProvider = Provider<FeatureService>((ref) {
  return FeatureService();
});

class FeatureService {
  bool isModuleEnabled(FeatureConfig config, String moduleKey) {
    return config.isEnabled(moduleKey);
  }

  String? getModuleKeyForRoute(String path) {
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    final topSegment = cleanPath.split('/')[0].toLowerCase();

    switch (topSegment) {
      case 'students':
      case 'student':
        return 'students';
      case 'parents':
      case 'parent':
        return 'parents';
      case 'teachers':
      case 'teacher':
        return 'teachers';
      case 'classes':
      case 'academics':
        return 'classes';
      case 'attendance':
        return 'attendance';
      case 'assignments':
        return 'assignments';
      case 'grades':
        return 'grades';
      case 'exams':
        return 'exams';
      case 'timetable':
        return 'timetable';
      case 'payments':
      case 'finance':
        return 'payments';
      case 'library':
        return 'library';
      case 'transport':
      case 'transportation':
        return 'transportation';
      case 'hostels':
      case 'hostel':
        return 'hostel';
      case 'canteen':
        return 'canteen';
      case 'facility':
        return 'laboratories';
      case 'discipline':
        return 'discipline';
      case 'support':
        return 'support';
      case 'communications':
      case 'messages':
        return 'messaging';
      case 'notifications':
        return 'notifications';
      case 'announcements':
        return 'announcements';
      case 'calendar':
        return 'events';
      case 'reports':
        return 'reports';
      case 'documents':
        return 'documents';
      case 'staff':
      case 'operations':
        return 'staff';
      case 'elearning':
        return 'elearning';
      case 'visitors':
        return 'visitors';
      case 'alumni':
        return 'alumni';
      case 'maya-ai':
      case 'bright-ai':
        return 'aiAssistant';
      default:
        return null;
    }
  }

  bool isRouteAllowed(FeatureConfig config, String path) {
    final moduleKey = getModuleKeyForRoute(path);
    if (moduleKey == null) return true;
    return isModuleEnabled(config, moduleKey);
  }
}
