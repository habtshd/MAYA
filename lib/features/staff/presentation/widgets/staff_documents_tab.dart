import 'package:flutter/material.dart';

class StaffDocument {
  final String id;
  final String name;
  final String category;
  final String uploadDate;
  final String? expirationDate;

  const StaffDocument({
    required this.id,
    required this.name,
    required this.category,
    required this.uploadDate,
    this.expirationDate,
  });
}

// Mock documents per staff ID
final Map<String, List<StaffDocument>> mockStaffDocuments = {
  'default': [
    const StaffDocument(
      id: 'd1',
      name: 'Employment Contract',
      category: 'HR',
      uploadDate: '2024-09-01',
    ),
    const StaffDocument(
      id: 'd2',
      name: 'Teaching Certification',
      category: 'Certification',
      uploadDate: '2024-08-15',
      expirationDate: '2026-08-15',
    ),
    const StaffDocument(
      id: 'd3',
      name: 'DBS / Background Check',
      category: 'Compliance',
      uploadDate: '2024-07-20',
      expirationDate: '2025-07-20',
    ),
    const StaffDocument(
      id: 'd4',
      name: 'First Aid Certificate',
      category: 'Training',
      uploadDate: '2024-06-10',
      expirationDate: '2027-06-10',
    ),
    const StaffDocument(
      id: 'd5',
      name: 'Performance Review – Term 1',
      category: 'Appraisal',
      uploadDate: '2025-01-15',
    ),
  ],
};

class StaffDocumentsTab extends StatelessWidget {
  final String staffId;

  const StaffDocumentsTab({super.key, required this.staffId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final documents =
        mockStaffDocuments[staffId] ?? mockStaffDocuments['default'] ?? [];

    if (documents.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.folder_open_rounded,
                  size: 40, color: Color(0xFF8B5CF6)),
            ),
            const SizedBox(height: 16),
            Text('No documents on file for this staff member',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Upload contracts, certifications, or appraisal documents.',
                style: TextStyle(
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.6))),
          ],
        ),
      );
    }

    // Check if any docs are near expiry (within 90 days)
    final now = DateTime.now();
    final expiringSoon = documents.where((d) {
      if (d.expirationDate == null) return false;
      try {
        final exp = DateTime.parse(d.expirationDate!);
        return exp.difference(now).inDays <= 90;
      } catch (_) {
        return false;
      }
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vault Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5B21B6), Color(0xFF8B5CF6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.cloud_done_rounded,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Encrypted Staff Document Vault',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                          '${documents.length} secure files · Contracts, Certs & Appraisals',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.upload_file_rounded,
                      color: Colors.white, size: 22),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Document upload coming soon…'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  tooltip: 'Upload Document',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Expiry Warning Banner
          if (expiringSoon.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Colors.orange, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${expiringSoon.length} document(s) expiring within 90 days. Please renew them.',
                      style: const TextStyle(
                          color: Colors.orange, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Documents List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: documents.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = documents[index];
              bool isExpiringSoon = false;
              if (doc.expirationDate != null) {
                try {
                  final exp = DateTime.parse(doc.expirationDate!);
                  isExpiringSoon = exp.difference(now).inDays <= 90;
                } catch (_) {}
              }

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: isExpiringSoon
                          ? Colors.orange.withValues(alpha: 0.5)
                          : const Color(0xFF8B5CF6).withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isExpiringSoon
                                ? Colors.orange
                                : const Color(0xFF8B5CF6))
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.description_rounded,
                          color: isExpiringSoon
                              ? Colors.orange
                              : const Color(0xFF8B5CF6),
                          size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(doc.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B5CF6)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(doc.category.toUpperCase(),
                                    style: const TextStyle(
                                        color: Color(0xFF8B5CF6),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ),
                              if (doc.expirationDate != null) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: (isExpiringSoon
                                            ? Colors.orange
                                            : const Color(0xFFEF4444))
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'EXP: ${doc.expirationDate}',
                                    style: TextStyle(
                                        color: isExpiringSoon
                                            ? Colors.orange
                                            : const Color(0xFFEF4444),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Uploaded ${doc.uploadDate} · Verified Vault Record',
                            style: TextStyle(
                                fontSize: 11,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_red_eye_rounded, size: 20),
                      color: const Color(0xFF8B5CF6),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Opening ${doc.name} in secure vault viewer…'),
                              behavior: SnackBarBehavior.floating),
                        );
                      },
                      tooltip: 'View Document',
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
