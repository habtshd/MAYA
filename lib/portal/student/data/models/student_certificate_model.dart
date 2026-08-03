import 'package:flutter/material.dart';

class StudentCertificateModel {
  final String id;
  final String title;
  final String issuer;
  final String issueDate;
  final String imageUrl;
  final Color themeColor;

  StudentCertificateModel({
    required this.id,
    required this.title,
    required this.issuer,
    required this.issueDate,
    required this.imageUrl,
    required this.themeColor,
  });
}
