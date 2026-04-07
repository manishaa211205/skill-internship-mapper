import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/matching_algorithm.dart';
import 'internship_details.dart';

class RecommendedPage extends StatefulWidget {
  const RecommendedPage({super.key});

  @override
  State<RecommendedPage> createState() => _RecommendedPageState();
}

class _RecommendedPageState extends State<RecommendedPage>
    with TickerProviderStateMixin {
  // ── Services ───────────────────────────────────────────────────────────────
  final SupabaseService service = SupabaseService();
  final supabase = Supabase.instance.client;

  List _ranked = [];
  bool isLoading = true;

  // ── Animation controllers ──────────────────────────────────────────────────
  late AnimationController _heroController;
  late AnimationController _listController;
  final List<AnimationController> _cardControllers = [];

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _bg         = Color(0xFF070A10);
  static const _card       = Color(0xFF0E1420);
  static const _cardBorder = Color(0xFF1A2235);
  static const _accent     = Color(0xFF00E5FF);
  static const _accentDim  = Color(0xFF0099BB);
  static const _gold       = Color(0xFFFFD060);
  static const _green      = Color(0xFF00E5A0);
  static const _amber      = Color(0xFFFFB547);
  static const _red        = Color(0xFFFF5C72);
  static const _textHi     = Color(0xFFEAF0FF);
  static const _textMid    = Color(0xFF8B96B0);
  static const _textLo     = Color(0xFF404860);

  static const _logoColors = [
    Color(0xFF6C63FF), Color(0xFF00C9A7), Color(0xFFFF6B6B),
    Color(0xFFFFD93D), Color(0xFF4ECDC4), Color(0xFFF7931E),
    Color(0xFF45B7D1), Color(0xFFFF8B94),
  ];

  // ── Safe match extraction ──────────────────────────────────────────────────
  /// Reads [internship]['match'], guards against null / NaN / Infinity,
  /// and clamps the result to [0, 100].
  double _safeMatch(dynamic internship) {
    final raw = internship['match'];
    if (raw == null) return 0.0;
    final value = (raw as num).toDouble();
    if (value.isNaN || value.isInfinite) return 0.0;
    return value.clamp(0.0, 100.0);
  }

  Color _matchColor(double pct) {
    if (pct >= 75) return _green;
    if (pct >= 45) return _amber;
    return _red;
  }

  String _matchLabel(double pct) {
    if (pct >= 75) return 'Excellent';
    if (pct >= 45) return 'Good';
    return 'Low';
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900),
    );
    _listController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600),
    );
    loadRecommendations();
  }

  @override
  void dispose() {
    _heroController.dispose();
    _listController.dispose();
    for (final c in _cardControllers) c.dispose();
    super.dispose();
  }

  // ── Data loading ───────────────────────────────────────────────────────────
  Future<void> loadRecommendations() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final studentSkills = await service.getStudentSkills(user.id);
    final internships   = await service.getInternships();

    final List results = [];
    for (var internship in internships) {
      final internshipSkills =
          await service.getInternshipSkills(internship['id']);
      final skills =
          internshipSkills.map<String>((e) => e['skill_name'] as String).toList();

      // Calculate raw match and sanitise immediately
      final rawMatch = MatchingAlgorithm.calculateMatch(studentSkills, skills);
      final safeMatchValue = (rawMatch.isNaN || rawMatch.isInfinite)
          ? 0.0
          : rawMatch.clamp(0.0, 100.0);

      internship['match'] = safeMatchValue;
      results.add(internship);
    }

    // Sort highest → lowest (safe — values are already sanitised)
    results.sort(
      (a, b) => (b['match'] as double).compareTo(a['match'] as double),
    );

    // Build per-card animation controllers (list items = index 1+)
    final listCount = results.length > 1 ? results.length - 1 : 0;
    for (int i = 0; i < listCount; i++) {
      _cardControllers.add(AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500),
      ));
    }

    setState(() {
      _ranked   = results;
      isLoading = false;
    });

    // Animate hero then stagger cards
    _heroController.forward();
    await Future.delayed(const Duration(milliseconds: 350));
    for (int i = 0; i < _cardControllers.length; i++) {
      await Future.delayed(const Duration(milliseconds: 55));
      if (mounted) _cardControllers[i].forward();
    }
  }

  // ── Root build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _blob(top: -80,   left: -80,   color: _accent,                  size: 300),
          _blob(bottom: 60, right: -100, color: const Color(0xFF6C63FF),  size: 260),
          _blob(top: 380,   right: 20,   color: _accentDim,               size: 160),
          SafeArea(
            child: isLoading ? _buildLoader() : _buildBody(),
          ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(color: Colors.transparent),
        ),
      ),
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _textHi, size: 16),
        ),
      ),
      title: const Text(
        'FOR YOU',
        style: TextStyle(
          color: _textHi, fontSize: 12,
          fontWeight: FontWeight.w800, letterSpacing: 4,
        ),
      ),
      centerTitle: true,
    );
  }

  // ── Loader ─────────────────────────────────────────────────────────────────
  Widget _buildLoader() {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 46, height: 46,
          child: CircularProgressIndicator(
            color: _accent, strokeWidth: 2,
            backgroundColor: _accent.withOpacity(0.12),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Analysing your skills...',
          style: TextStyle(color: _textMid, fontSize: 13, letterSpacing: 0.5),
        ),
      ]),
    );
  }

  // ── Body ───────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    if (_ranked.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.search_off_rounded, color: _textLo, size: 56),
          const SizedBox(height: 14),
          const Text(
            'No matches yet.\nAdd skills to get recommendations.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textMid, fontSize: 14, height: 1.6),
          ),
        ]),
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildSectionLabel()),
        SliverToBoxAdapter(child: _buildHeroCard()),
        if (_ranked.length > 1)
          SliverToBoxAdapter(child: _buildOtherLabel()),
        if (_ranked.length > 1)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final dataIndex = i + 1;
                  final ctrl = i < _cardControllers.length
                      ? _cardControllers[i]
                      : null;

                  Widget card = _buildRankCard(dataIndex, i + 2);

                  if (ctrl != null) {
                    card = AnimatedBuilder(
                      animation: ctrl,
                      builder: (context, child) {
                        final anim = CurvedAnimation(
                            parent: ctrl, curve: Curves.easeOutCubic);
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.12), end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: card,
                    );
                  }
                  return card;
                },
                childCount: _ranked.length - 1,
              ),
            ),
          ),
      ],
    );
  }

  // ── Section label ──────────────────────────────────────────────────────────
  Widget _buildSectionLabel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: FadeTransition(
        opacity: CurvedAnimation(
            parent: _heroController, curve: const Interval(0, 0.5)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _accent.withOpacity(0.25)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 6, height: 6,
                  decoration: const BoxDecoration(
                      color: _accent, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                const Text('AI-POWERED', style: TextStyle(
                  color: _accent, fontSize: 10,
                  fontWeight: FontWeight.w700, letterSpacing: 1.5,
                )),
              ]),
            ),
            const Spacer(),
            Text('${_ranked.length} matches',
                style: const TextStyle(color: _textMid, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ── HERO card ──────────────────────────────────────────────────────────────
  Widget _buildHeroCard() {
    final internship = _ranked[0];
    final double match = _safeMatch(internship);   // ← safe read
    final matchColor   = _matchColor(match);
    final logoColor    = _logoColors[0 % _logoColors.length];

    final heroAnim = CurvedAnimation(
        parent: _heroController,
        curve: const Interval(0.1, 0.85, curve: Curves.easeOutCubic));

    return FadeTransition(
      opacity: heroAnim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(heroAnim),
        child: GestureDetector(
          onTap: () => _openDetails(internship),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                colors: [
                  _accent.withOpacity(0.18),
                  const Color(0xFF6C63FF).withOpacity(0.10),
                  _card,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: _accent.withOpacity(0.35), width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: _accent.withOpacity(0.12),
                    blurRadius: 40, spreadRadius: 2),
                BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top ribbon
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        _gold.withOpacity(0.20),
                        _accent.withOpacity(0.08),
                      ]),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('🏆', style: TextStyle(fontSize: 13)),
                        SizedBox(width: 7),
                        Text('BEST MATCH', style: TextStyle(
                          color: _gold, fontSize: 11,
                          fontWeight: FontWeight.w800, letterSpacing: 2.5,
                        )),
                        SizedBox(width: 7),
                        Text('🏆', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Company row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _logoAvatar(
                                internship['company_name'] ?? '?', logoColor,
                                size: 62, radius: 18),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(internship['role'] ?? '',
                                      style: const TextStyle(
                                        color: _textHi, fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      )),
                                  const SizedBox(height: 4),
                                  Text(internship['company_name'] ?? '',
                                      style: const TextStyle(
                                          color: _textMid, fontSize: 13)),
                                  const SizedBox(height: 8),
                                  _tagsRow(internship),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Match score section
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _arcWidget(match, matchColor,
                                size: 76, strokeWidth: 5.5, fontSize: 18),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${_matchLabel(match)} Match',
                                      style: TextStyle(
                                        color: matchColor, fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      )),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: match / 100,
                                      minHeight: 7,
                                      backgroundColor:
                                          Colors.white.withOpacity(0.07),
                                      valueColor:
                                          AlwaysStoppedAnimation(matchColor),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${match.toStringAsFixed(0)}% of required skills matched',
                                    style: const TextStyle(
                                        color: _textMid, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Apply button
                        GestureDetector(
                          onTap: () => _openDetails(internship),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  matchColor,
                                  matchColor.withOpacity(0.7)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: matchColor.withOpacity(0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                'View & Apply →',
                                style: TextStyle(
                                  color: Colors.white, fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Other matches label ────────────────────────────────────────────────────
  Widget _buildOtherLabel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
      child: Row(children: [
        const Text('Other Matches', style: TextStyle(
          color: _textHi, fontSize: 16,
          fontWeight: FontWeight.w700, letterSpacing: -0.3,
        )),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('${_ranked.length - 1}',
              style: const TextStyle(
                  color: _textMid, fontSize: 11, fontWeight: FontWeight.w600)),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: const Row(children: [
            Icon(Icons.arrow_downward_rounded, color: _textLo, size: 12),
            SizedBox(width: 4),
            Text('Best first',
                style: TextStyle(color: _textMid, fontSize: 11)),
          ]),
        ),
      ]),
    );
  }

  // ── Rank card (#2 onwards) ─────────────────────────────────────────────────
  Widget _buildRankCard(int dataIndex, int rank) {
    final internship = _ranked[dataIndex];
    final double match = _safeMatch(internship);   // ← safe read
    final matchColor   = _matchColor(match);
    final logoColor    = _logoColors[dataIndex % _logoColors.length];

    return GestureDetector(
      onTap: () => _openDetails(internship),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 22,
              child: Text('#$rank',
                  style: const TextStyle(
                    color: _textLo, fontSize: 11,
                    fontWeight: FontWeight.w700, letterSpacing: 0.5,
                  )),
            ),
            const SizedBox(width: 6),
            _logoAvatar(internship['company_name'] ?? '?', logoColor,
                size: 48, radius: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(internship['role'] ?? '',
                      style: const TextStyle(
                        color: _textHi, fontSize: 14,
                        fontWeight: FontWeight.w700, letterSpacing: -0.2,
                      )),
                  const SizedBox(height: 3),
                  Text(internship['company_name'] ?? '',
                      style:
                          const TextStyle(color: _textMid, fontSize: 12)),
                  const SizedBox(height: 7),
                  Row(children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: match / 100,
                          minHeight: 4,
                          backgroundColor: Colors.white.withOpacity(0.06),
                          valueColor: AlwaysStoppedAnimation(matchColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${match.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: matchColor, fontSize: 11,
                          fontWeight: FontWeight.w700,
                        )),
                  ]),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _arcWidget(match, matchColor,
                size: 48, strokeWidth: 4, fontSize: 12),
            const SizedBox(width: 6),
            Icon(Icons.arrow_forward_ios_rounded, color: _textLo, size: 13),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  void _openDetails(dynamic internship) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            InternshipDetails(internship: internship),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(
                  parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Widget _logoAvatar(String name, Color color,
      {double size = 52, double radius = 14}) {
    final initials = name
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.55)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.30),
              blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Center(
        child: Text(initials,
            style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800,
              fontSize: size * 0.33, letterSpacing: 0.5,
            )),
      ),
    );
  }

  Widget _tagsRow(Map internship) {
    final tags = <String>[];
    if (internship['location'] != null) tags.add(internship['location'] as String);
    if (internship['type'] != null)     tags.add(internship['type'] as String);
    if (internship['stipend'] != null)  tags.add(internship['stipend'] as String);
    if (tags.isEmpty) tags.add('Internship');

    return Wrap(
      spacing: 6, runSpacing: 6,
      children: tags.map((t) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
          ),
          child: Text(t,
              style: const TextStyle(
                color: _textMid, fontSize: 11, letterSpacing: 0.2,
              )),
        );
      }).toList(),
    );
  }

  Widget _arcWidget(double pct, Color color,
      {required double size,
      required double strokeWidth,
      required double fontSize}) {
    // Final safety clamp so the painter never sees NaN/Infinity
    final safePct = pct.isNaN || pct.isInfinite ? 0.0 : pct.clamp(0.0, 100.0);
    return SizedBox(
      width: size, height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(
          size: Size(size, size),
          painter: _ArcPainter(
            percent: safePct / 100,
            color: color,
            strokeWidth: strokeWidth,
          ),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${safePct.toStringAsFixed(0)}%',
              style: TextStyle(
                color: color, fontSize: fontSize,
                fontWeight: FontWeight.w800, height: 1,
              )),
          Text('match',
              style: TextStyle(
                color: color.withOpacity(0.55),
                fontSize: fontSize * 0.6,
                letterSpacing: 0.2,
              )),
        ]),
      ]),
    );
  }

  Widget _blob({
    double? top, double? bottom, double? left, double? right,
    required Color color, required double size,
  }) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: IgnorePointer(
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color.withOpacity(0.09), Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Arc CustomPainter ──────────────────────────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final double percent; // always in [0, 1]
  final Color color;
  final double strokeWidth;

  const _ArcPainter({
    required this.percent,
    required this.color,
    this.strokeWidth = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx     = size.width / 2;
    final cy     = size.height / 2;
    final radius = (size.width - strokeWidth * 1.5) / 2;

    // Track ring
    canvas.drawCircle(
      Offset(cx, cy), radius,
      Paint()
        ..color       = color.withOpacity(0.12)
        ..style       = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap   = StrokeCap.round,
    );

    // Progress arc — percent is guaranteed [0,1] so sweep angle is safe
    if (percent > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        -math.pi / 2,
        2 * math.pi * percent,
        false,
        Paint()
          ..color       = color
          ..style       = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap   = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.percent != percent ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}