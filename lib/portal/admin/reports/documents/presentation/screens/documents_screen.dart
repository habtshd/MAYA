import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/reports/documents/presentation/providers/documents_provider.dart';
import 'package:maya_flutter/portal/admin/reports/documents/data/models/document_model.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  bool _isGridView = false; // View mode switch (Grid vs Table)
  final _categories = const [
    'All Documents',
    'Student Documents',
    'Reports & Assessments',
    'Shared',
    'Templates',
    'Archived Documents',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref
            .read(documentsProvider.notifier)
            .setCategoryFilter(_categories[_tabController.index]);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(documentsProvider);
    final theme = Theme.of(context);
    final maya = theme.extension<MayaColors>()!;
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final docs = ref.read(documentsProvider.notifier).filteredDocuments;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, theme, maya, state, isDesktop),
            _buildTabBar(theme),
            Expanded(
              child: state.isLoading
                  ? _buildLoadingSkeleton(theme)
                  : state.error != null
                      ? _buildError(theme, state.error!)
                      : docs.isEmpty
                          ? _buildEmptyState(theme, maya)
                          : (isDesktop && !_isGridView)
                              ? _buildDesktopTable(context, theme, docs)
                              : _buildCardsGrid(
                                  context, theme, docs, isDesktop),
            ),
          ],
        ),
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
              onPressed: () => _showUploadDialog(context),
              backgroundColor: const Color(0xFF8B5CF6),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: const Text('Upload'),
            )
          : null,
    );
  }

  // ── HEADER & CLOUD VAULT DASHBOARD ───────────────────────────────────────
  Widget _buildHeader(BuildContext context, ThemeData theme, MayaColors maya,
      DocumentsState state, bool isDesktop) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title & View Options
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.cloud_done_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Cloud Document Vault',
                            style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5)),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('256-BIT ENCRYPTED',
                              style: TextStyle(
                                  color: Color(0xFF8B5CF6),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.6)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                        'Secure school records, policies, and curriculum repository',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.6))),
                  ],
                ),
              ),
              if (isDesktop) ...[
                // View toggle
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.table_rows_rounded,
                            size: 18,
                            color: !_isGridView
                                ? const Color(0xFF8B5CF6)
                                : Colors.grey),
                        tooltip: 'Table View',
                        onPressed: () => setState(() => _isGridView = false),
                      ),
                      IconButton(
                        icon: Icon(Icons.grid_view_rounded,
                            size: 18,
                            color: _isGridView
                                ? const Color(0xFF8B5CF6)
                                : Colors.grey),
                        tooltip: 'Grid Cards View',
                        onPressed: () => setState(() => _isGridView = true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                _buildSortDropdown(),
                const SizedBox(width: 14),
                ElevatedButton.icon(
                  onPressed: () => _showUploadDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    elevation: 3,
                    shadowColor: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: state.isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.cloud_upload_outlined, size: 18),
                  label: const Text('Upload File',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Storage Quota Bar & Quick Folder Cards
          _buildStorageQuotaBar(theme),
          const SizedBox(height: 16),
          _buildQuickFolderGrid(context, theme, isDesktop),
          const SizedBox(height: 18),

          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search vault by filename, owner, or category…',
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 20, color: Color(0xFF8B5CF6)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(documentsProvider.notifier).setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: theme.scaffoldBackgroundColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              isDense: true,
            ),
            onChanged: (v) =>
                ref.read(documentsProvider.notifier).setSearchQuery(v),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageQuotaBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.storage_rounded,
                      size: 18, color: Color(0xFF8B5CF6)),
                  SizedBox(width: 8),
                  Text('School Vault Quota: 24.8 GB used of 100 GB (24.8%)',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              Text('75.2 GB Free',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.6))),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                      flex: 35,
                      child: Container(color: const Color(0xFF8B5CF6))),
                  Expanded(
                      flex: 25,
                      child: Container(color: const Color(0xFF3B82F6))),
                  Expanded(
                      flex: 20,
                      child: Container(color: const Color(0xFF10B981))),
                  Expanded(
                      flex: 20,
                      child: Container(color: const Color(0xFFF59E0B))),
                  Expanded(
                      flex: 300,
                      child: Container(
                          color: theme.dividerColor.withValues(alpha: 0.2))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildQuotaLegend(
                  'Student Docs (8.4 GB)', const Color(0xFF8B5CF6)),
              _buildQuotaLegend('Reports (6.2 GB)', const Color(0xFF3B82F6)),
              _buildQuotaLegend(
                  'Shared Files (5.1 GB)', const Color(0xFF10B981)),
              _buildQuotaLegend('Templates (5.1 GB)', const Color(0xFFF59E0B)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildQuickFolderGrid(
      BuildContext context, ThemeData theme, bool isDesktop) {
    final folders = [
      {
        'title': 'Student Documents',
        'count': '184 files',
        'color': const Color(0xFF8B5CF6),
        'idx': 1
      },
      {
        'title': 'Reports & Assessments',
        'count': '92 files',
        'color': const Color(0xFF3B82F6),
        'idx': 2
      },
      {
        'title': 'Shared',
        'count': '64 files',
        'color': const Color(0xFF10B981),
        'idx': 3
      },
      {
        'title': 'Templates',
        'count': '18 files',
        'color': const Color(0xFFF59E0B),
        'idx': 4
      },
    ];

    if (isDesktop) {
      return Row(
        children: folders
            .map((f) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _FolderItemCard(
                      title: f['title'] as String,
                      count: f['count'] as String,
                      color: f['color'] as Color,
                      onTap: () {
                        _tabController.animateTo(f['idx'] as int);
                      },
                    ),
                  ),
                ))
            .toList(),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.3,
      children: folders
          .map((f) => _FolderItemCard(
                title: f['title'] as String,
                count: f['count'] as String,
                color: f['color'] as Color,
                onTap: () => _tabController.animateTo(f['idx'] as int),
              ))
          .toList(),
    );
  }

  Widget _buildSortDropdown() {
    final state = ref.watch(documentsProvider);
    const sorts = {
      'date': 'Sort: Date',
      'name': 'Sort: Name',
      'size': 'Sort: Size',
      'owner': 'Sort: Owner'
    };
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: state.sortBy,
        isDense: true,
        borderRadius: BorderRadius.circular(8),
        items: sorts.entries
            .map((e) => DropdownMenuItem(
                value: e.key,
                child: Text(e.value, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) => ref.read(documentsProvider.notifier).setSortBy(v!),
      ),
    );
  }

  // ── TAB BAR ──────────────────────────────────────────────────────────────
  Widget _buildTabBar(ThemeData theme) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor:
            theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
        indicator: BoxDecoration(
          color: const Color(0xFF8B5CF6),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 18),
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: _categories.map((c) => Tab(height: 36, text: c)).toList(),
      ),
    );
  }

  // ── DESKTOP TABLE VIEW ──────────────────────────────────────────────────
  Widget _buildDesktopTable(
      BuildContext context, ThemeData theme, List<DocumentModel> docs) {
    final dateFormat = DateFormat('MMM d, yyyy');
    return MayaFadeSlideIn(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1300),
            child: Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.15)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 960),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                          theme.scaffoldBackgroundColor),
                      showCheckboxColumn: false,
                      dataRowMaxHeight: 68,
                      dataRowMinHeight: 56,
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(
                            label: Text('File Name & Icon',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Vault Folder',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('File Size',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Uploaded By',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Modified Date',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Actions',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: docs.asMap().entries.map((entry) {
                        final i = entry.key;
                        final d = entry.value;
                        return DataRow(
                          color: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.hovered)) {
                              return const Color(0xFF8B5CF6)
                                  .withValues(alpha: 0.05);
                            }
                            return i.isEven
                                ? Colors.transparent
                                : theme.scaffoldBackgroundColor
                                    .withValues(alpha: 0.5);
                          }),
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  _buildFileIcon(d.mimeType),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(d.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                                _buildCategoryChip(d.category, d.isArchived)),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(d.fileSizeLabel,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            )),
                            DataCell(Row(
                              children: [
                                CircleAvatar(
                                  radius: 11,
                                  backgroundColor: const Color(0xFF8B5CF6)
                                      .withValues(alpha: 0.2),
                                  child: Text(
                                      d.owner.isNotEmpty ? d.owner[0] : 'U',
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF8B5CF6),
                                          fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 6),
                                Text(d.owner,
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            )),
                            DataCell(Text(dateFormat.format(d.modifiedAt),
                                style: const TextStyle(fontSize: 12))),
                            DataCell(_buildDocumentActions(context, d)),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentActions(BuildContext context, DocumentModel d) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: 'Download File',
          child: IconButton(
            icon: const Icon(Icons.download_rounded, size: 18),
            onPressed: () => _showSnack(context, 'Downloading ${d.name}…'),
            color: const Color(0xFF8B5CF6),
            splashRadius: 18,
          ),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, size: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          onSelected: (action) => _handleDocAction(context, action, d),
          itemBuilder: (_) => [
            const PopupMenuItem(
                value: 'share',
                child: Row(children: [
                  Icon(Icons.share_outlined, size: 16),
                  SizedBox(width: 8),
                  Text('Share Secure Link')
                ])),
            if (!d.isArchived)
              const PopupMenuItem(
                  value: 'archive',
                  child: Row(children: [
                    Icon(Icons.archive_outlined, size: 16),
                    SizedBox(width: 8),
                    Text('Move to Archive')
                  ])),
            const PopupMenuItem(
              value: 'delete',
              child: Row(children: [
                Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
                SizedBox(width: 8),
                Text('Delete Permanently',
                    style: TextStyle(color: Color(0xFFEF4444))),
              ]),
            ),
          ],
        ),
      ],
    );
  }

  // ── CARDS GRID (Mobile & Grid Mode) ──────────────────────────────────────
  Widget _buildCardsGrid(BuildContext context, ThemeData theme,
      List<DocumentModel> docs, bool isDesktop) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final width = MediaQuery.of(context).size.width;
    final crossCount = isDesktop ? 3 : (width < 540 ? 1 : 2);
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossCount,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: isDesktop ? 1.7 : 1.4,
      ),
      itemCount: docs.length,
      itemBuilder: (context, i) {
        final d = docs[i];
        return MayaFadeSlideIn(
          delay: Duration(milliseconds: i * 40),
          child: MayaHoverCard(
            child: GestureDetector(
              onLongPress: () => _showDocumentBottomSheet(context, d),
              onTap: () => _showDocumentBottomSheet(context, d),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.15)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildFileIcon(d.mimeType),
                        const Spacer(),
                        _buildCategoryChip(d.category, d.isArchived),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(d.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const Spacer(),
                    Divider(color: theme.dividerColor.withValues(alpha: 0.1)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(d.fileSizeLabel,
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                        const Spacer(),
                        Text(d.owner,
                            style: TextStyle(
                                fontSize: 11,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.6))),
                        const SizedBox(width: 8),
                        Text(dateFormat.format(d.modifiedAt),
                            style: TextStyle(
                                fontSize: 10,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.4))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDocumentBottomSheet(BuildContext context, DocumentModel d) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: theme.dividerColor,
                        borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(children: [
              _buildFileIcon(d.mimeType),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(d.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)))
            ]),
            const SizedBox(height: 16),
            ListTile(
                leading: const Icon(Icons.download_rounded,
                    color: Color(0xFF8B5CF6)),
                title: const Text('Download File'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showSnack(context, 'Downloading…');
                }),
            ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Share Secure Link'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showSnack(context, 'Share link copied');
                }),
            if (!d.isArchived)
              ListTile(
                  leading: const Icon(Icons.archive_outlined),
                  title: const Text('Move to Archive'),
                  onTap: () {
                    Navigator.pop(ctx);
                    ref.read(documentsProvider.notifier).archiveDocument(d.id);
                  }),
            ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                title: const Text('Delete Permanently',
                    style: TextStyle(color: Color(0xFFEF4444))),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete(context, d);
                }),
          ],
        ),
      ),
    );
  }

  // ── FILE ICON ─────────────────────────────────────────────────────────────
  Widget _buildFileIcon(String mimeType) {
    IconData icon;
    Color color;
    if (mimeType.contains('pdf')) {
      icon = Icons.picture_as_pdf_rounded;
      color = const Color(0xFFEF4444);
    } else if (mimeType.contains('image')) {
      icon = Icons.image_rounded;
      color = const Color(0xFF10B981);
    } else if (mimeType.contains('word') || mimeType.contains('docx')) {
      icon = Icons.description_rounded;
      color = const Color(0xFF3B82F6);
    } else if (mimeType.contains('sheet') || mimeType.contains('excel')) {
      icon = Icons.table_chart_rounded;
      color = const Color(0xFF10B981);
    } else {
      icon = Icons.insert_drive_file_rounded;
      color = const Color(0xFF8B5CF6);
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildCategoryChip(String category, bool isArchived) {
    if (isArchived) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6)),
        child: const Text('Archived',
            style: TextStyle(
                color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
      );
    }
    final colors = {
      'Student Documents': const Color(0xFF8B5CF6),
      'Reports & Assessments': const Color(0xFF3B82F6),
      'Shared': const Color(0xFF10B981),
      'Templates': const Color(0xFFF59E0B),
    };
    final color = colors[category] ?? Colors.grey;
    final short = {
          'Student Documents': 'Student',
          'Reports & Assessments': 'Reports',
          'Shared': 'Shared',
          'Templates': 'Template',
        }[category] ??
        category;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6)),
      child: Text(short,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  // ── UPLOAD DIALOG ────────────────────────────────────────────────────────
  void _showUploadDialog(BuildContext context) {
    String selectedCategory = 'Shared';
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.cloud_upload_outlined,
                  color: Color(0xFF8B5CF6), size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Upload Vault Document',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                        style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.04),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.cloud_upload_rounded,
                          size: 44, color: Color(0xFF8B5CF6)),
                      SizedBox(height: 8),
                      Text('Drop files to vault repository or click to browse',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13)),
                      SizedBox(height: 4),
                      Text('Encrypted PDF, DOCX, XLSX, JPG up to 100MB',
                          style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Document Name',
                    hintText: 'e.g. 2026 Policy Manual.pdf',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Target Category Folder',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                  items: [
                    'Student Documents',
                    'Reports & Assessments',
                    'Shared',
                    'Templates'
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setS(() => selectedCategory = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
              label: const Text('Secure Upload',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                Navigator.pop(ctx);
                await ref.read(documentsProvider.notifier).simulateUpload(
                      name: nameController.text.isEmpty
                          ? 'New Document.pdf'
                          : nameController.text,
                      category: selectedCategory,
                      fileSizeBytes: 512000,
                      mimeType: 'application/pdf',
                    );
                if (context.mounted) {
                  _showSnack(context, 'Document uploaded securely to vault');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleDocAction(BuildContext context, String action, DocumentModel d) {
    switch (action) {
      case 'share':
        _showSnack(context, 'Share link copied');
      case 'archive':
        ref.read(documentsProvider.notifier).archiveDocument(d.id);
        _showSnack(context, 'Document archived');
      case 'delete':
        _confirmDelete(context, d);
    }
  }

  void _confirmDelete(BuildContext context, DocumentModel d) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete Document'),
        content: Text(
            'Are you sure you want to permanently delete "${d.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(documentsProvider.notifier).deleteDocument(d.id);
              _showSnack(context, 'Document deleted');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ── LOADING ───────────────────────────────────────────────────────────────
  Widget _buildLoadingSkeleton(ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: 6,
      itemBuilder: (_, i) => _DocSkeletonRow(theme: theme),
    );
  }

  Widget _buildEmptyState(ThemeData theme, MayaColors maya) {
    return Center(
      child: MayaFadeSlideIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                  shape: BoxShape.circle),
              child: const Icon(Icons.folder_open_rounded,
                  size: 48, color: Color(0xFF8B5CF6)),
            ),
            const SizedBox(height: 20),
            Text('No documents found in this folder',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                'Upload your first document to this category or adjust search filters.',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }

  Widget _buildError(ThemeData theme, String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
          const SizedBox(height: 16),
          Text('Failed to load vault documents',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: const Color(0xFFEF4444))),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () =>
                ref.read(documentsProvider.notifier).fetchDocuments(),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _FolderItemCard extends StatelessWidget {
  final String title;
  final String count;
  final Color color;
  final VoidCallback onTap;

  const _FolderItemCard({
    required this.title,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.folder_rounded, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(count,
                      style: TextStyle(
                          fontSize: 11,
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.6))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocSkeletonRow extends StatefulWidget {
  final ThemeData theme;
  const _DocSkeletonRow({required this.theme});

  @override
  State<_DocSkeletonRow> createState() => _DocSkeletonRowState();
}

class _DocSkeletonRowState extends State<_DocSkeletonRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 64,
        decoration: BoxDecoration(
          color: Color.lerp(widget.theme.cardColor,
              widget.theme.dividerColor.withValues(alpha: 0.15), _anim.value),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class MayaFadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const MayaFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutQuart,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

class MayaHoverCard extends StatefulWidget {
  final Widget child;
  const MayaHoverCard({super.key, required this.child});

  @override
  State<MayaHoverCard> createState() => _MayaHoverCardState();
}

class _MayaHoverCardState extends State<MayaHoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        child: widget.child,
      ),
    );
  }
}
