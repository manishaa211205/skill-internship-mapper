import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'internship_details.dart';

class InternshipList extends StatefulWidget {
  const InternshipList({super.key});

  @override
  State<InternshipList> createState() => _InternshipListState();
}

class _InternshipListState extends State<InternshipList> {
  final SupabaseService _service = SupabaseService();
  final TextEditingController _searchController = TextEditingController();

  List _internships = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';
  String _sortBy = 'created_at';

  static const List<String> _filters = [
    'All', 'Tech', 'Finance', 'Design', 'Marketing',
  ];

  static const Map<String, String> _sortOptions = {
    'created_at':   'Recent',
    'stipend':      'Stipend ↓',
    'company_name': 'Company A-Z',
  };

  // ── Lifecycle ────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadInternships();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // ── Data ─────────────────────────────────────────────────────────────────
  void _onSearchChanged() {
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _loadInternships();
    });
  }

  Future<void> _loadInternships() async {
    setState(() => _isLoading = true);
    final data = await _service.getInternships();
    setState(() {
      _internships = data;
      _isLoading = false;
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterChips(),
            _buildSortRow(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF5B9BD5)),
      );
    }
    if (_internships.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      itemCount: _internships.length,
      itemBuilder: (context, index) => _InternshipCard(
        internship: _internships[index] as Map,
        searchQuery: _searchController.text.trim(),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InternshipDetails(internship: _internships[index] as Map),
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(bottom: BorderSide(color: Color(0xFF222222))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CircleBtn(
                icon: Icons.arrow_back,
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Internships',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF0F0F0),
                      ),
                    ),
                    Text(
                      '${_internships.length} opportunities found',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF555555)),
                    ),
                  ],
                ),
              ),
              const _CircleBtn(icon: Icons.notifications_outlined),
            ],
          ),
          const SizedBox(height: 12),
          _buildSearchField(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      style: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Search roles, companies, skills...',
        hintStyle: const TextStyle(color: Color(0xFF555555), fontSize: 13),
        prefixIcon:
            const Icon(Icons.search, color: Color(0xFF555555), size: 18),
        suffixIcon: _searchController.text.isNotEmpty
            ? GestureDetector(
                onTap: () {
                  _searchController.clear();
                  _loadInternships();
                },
                child: const Icon(Icons.close,
                    color: Color(0xFF555555), size: 18),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF7C3AED)),
        ),
      ),
    );
  }

  // ── Filter chips ──────────────────────────────────────────────────────────
  Widget _buildFilterChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isActive = _selectedFilter == _filters[index];
          return GestureDetector(
            onTap: () {
              setState(() => _selectedFilter = _filters[index]);
              _loadInternships();
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF1E3A5F)
                    : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFF2D5A8E)
                      : const Color(0xFF2A2A2A),
                ),
              ),
              child: Text(
                _filters[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF5B9BD5)
                      : const Color(0xFF888888),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Sort row ──────────────────────────────────────────────────────────────
  Widget _buildSortRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        children: [
          const Text('Sort:',
              style: TextStyle(fontSize: 11, color: Color(0xFF555555))),
          const SizedBox(width: 8),
          ..._sortOptions.entries.map((entry) {
            final isActive = _sortBy == entry.key;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () {
                  setState(() => _sortBy = entry.key);
                  _loadInternships();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF2a1f3d)
                        : const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive
                          ? const Color(0xFF5B3AED)
                          : const Color(0xFF2A2A2A),
                    ),
                  ),
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isActive
                          ? const Color(0xFF9B6BFF)
                          : const Color(0xFF888888),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, color: Color(0xFF333333), size: 48),
          const SizedBox(height: 12),
          Text(
            _searchController.text.isEmpty
                ? 'No internships available'
                : 'No results for "${_searchController.text}"',
            style:
                const TextStyle(color: Color(0xFF555555), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ── Reusable circle button ────────────────────────────────────────────────────
class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _CircleBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF2A2A2A)),
        ),
        child: Icon(icon, color: const Color(0xFF888888), size: 18),
      ),
    );
  }
}

// ── Internship card ───────────────────────────────────────────────────────────
class _InternshipCard extends StatelessWidget {
  final Map internship;
  final String searchQuery;
  final VoidCallback onTap;

  const _InternshipCard({
    required this.internship,
    required this.searchQuery,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String company = internship['company_name']?.toString() ?? '';
    final String role    = internship['role']?.toString() ?? '';
    final String location = internship['location']?.toString() ?? '';

    // ✅ FIX: Always convert to String — Supabase returns stipend/duration as int
    final String stipend  = internship['stipend']?.toString() ?? '';
    final String duration = internship['duration']?.toString() ?? '';

    final String initial = company.isNotEmpty ? company[0].toUpperCase() : '?';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF252525)),
        ),
        child: Row(
          children: [
            // Company initial avatar
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF0D1F35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E3A5F)),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF5B9BD5),
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(
                    text: role,
                    query: searchQuery,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE8E8E8),
                    ),
                  ),
                  const SizedBox(height: 2),
                  _HighlightText(
                    text: '$company · $location',
                    query: searchQuery,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF666666)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _MetaTag(stipend, isBlue: true),
                      const SizedBox(width: 6),
                      _MetaTag(duration),
                      const SizedBox(width: 6),
                      const _MetaTag('● Hiring', isGreen: true),
                    ],
                  ),
                ],
              ),
            ),

            // Chevron
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E1E),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                size: 16,
                color: Color(0xFF555555),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Highlight matching search text ────────────────────────────────────────────
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;

  const _HighlightText({
    required this.text,
    required this.query,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style, overflow: TextOverflow.ellipsis);
    }

    final lower = text.toLowerCase();
    final q     = query.toLowerCase();
    final idx   = lower.indexOf(q);

    if (idx == -1) {
      return Text(text, style: style, overflow: TextOverflow.ellipsis);
    }

    return RichText(
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + q.length),
            style: style.copyWith(
              backgroundColor: const Color(0xFF2D1F55),
              color: const Color(0xFFB48BFF),
            ),
          ),
          TextSpan(text: text.substring(idx + q.length)),
        ],
      ),
    );
  }
}

// ── Meta tag (stipend / duration / status) ────────────────────────────────────
class _MetaTag extends StatelessWidget {
  final String label;
  final bool isBlue;
  final bool isGreen;

  const _MetaTag(this.label, {this.isBlue = false, this.isGreen = false});

  @override
  Widget build(BuildContext context) {
    final Color bg, textColor, border;

    if (isBlue) {
      bg        = const Color(0xFF0D1F35);
      textColor = const Color(0xFF5B9BD5);
      border    = const Color(0xFF1E3A5F);
    } else if (isGreen) {
      bg        = const Color(0x1F4CAF50);
      textColor = const Color(0xFF66BB6A);
      border    = const Color(0x334CAF50);
    } else {
      bg        = const Color(0xFF1E1E1E);
      textColor = const Color(0xFF666666);
      border    = const Color(0xFF2A2A2A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w500, color: textColor),
      ),
    );
  }
}