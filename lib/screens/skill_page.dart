import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class SkillPage extends StatefulWidget {
  const SkillPage({super.key});

  @override
  State<SkillPage> createState() => _SkillPageState();
}

class _SkillPageState extends State<SkillPage> with TickerProviderStateMixin {
  // ── Services ───────────────────────────────────────────────────────────────
  final TextEditingController skillController = TextEditingController();
  final SupabaseService service = SupabaseService();
  final supabase = Supabase.instance.client;

  bool isLoading = false;
  List<String> skills = [];

  // ── Animation controllers ──────────────────────────────────────────────────
  late AnimationController _headerCtrl;
  late AnimationController _inputCtrl;
  final List<AnimationController> _chipCtrl = [];
  AnimationController? _addingCtrl;

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _bg        = Color(0xFF07090F);
  static const _surface   = Color(0xFF0D1018);
  static const _cardBg    = Color(0xFF111520);
  static const _border    = Color(0xFF1C2130);
  static const _violet    = Color(0xFF7C6EFF);
  static const _violetDim = Color(0xFF5548CC);
  static const _mint      = Color(0xFF00E5A0);
  static const _textPri   = Color(0xFFE4EAF8);
  static const _textMuted = Color(0xFF4E5870);
  static const _textSub   = Color(0xFF8491AA);
  static const _inputFill = Color(0xFF0F1320);

  // ── Skill → icon + colour mapping ─────────────────────────────────────────
  static const _categoryData = [
    _SkillMeta('flutter',    Icons.phone_android_rounded,    Color(0xFF54C5F8)),
    _SkillMeta('dart',       Icons.developer_mode_rounded,   Color(0xFF54C5F8)),
    _SkillMeta('python',     Icons.code_rounded,             Color(0xFFFFD55F)),
    _SkillMeta('java',       Icons.coffee_rounded,           Color(0xFFFF8C42)),
    _SkillMeta('javascript', Icons.javascript_rounded,       Color(0xFFFFD55F)),
    _SkillMeta('react',      Icons.hub_rounded,              Color(0xFF61DAFB)),
    _SkillMeta('sql',        Icons.storage_rounded,          Color(0xFF00B4D8)),
    _SkillMeta('figma',      Icons.design_services_rounded,  Color(0xFFFF7262)),
    _SkillMeta('machine',    Icons.psychology_rounded,       Color(0xFFBB86FC)),
    _SkillMeta('ml',         Icons.psychology_rounded,       Color(0xFFBB86FC)),
    _SkillMeta('ai',         Icons.auto_awesome_rounded,     Color(0xFFBB86FC)),
    _SkillMeta('node',       Icons.dns_rounded,              Color(0xFF83CD29)),
    _SkillMeta('css',        Icons.palette_rounded,          Color(0xFF2965F1)),
    _SkillMeta('html',       Icons.language_rounded,         Color(0xFFE44D26)),
    _SkillMeta('git',        Icons.merge_type_rounded,       Color(0xFFF05032)),
    _SkillMeta('aws',        Icons.cloud_rounded,            Color(0xFFFF9900)),
    _SkillMeta('docker',     Icons.inventory_2_rounded,      Color(0xFF0DB7ED)),
    _SkillMeta('kotlin',     Icons.android_rounded,          Color(0xFF7F52FF)),
    _SkillMeta('swift',      Icons.apple_rounded,            Color(0xFFFF6961)),
    _SkillMeta('c++',        Icons.memory_rounded,           Color(0xFF9ECCED)),
    _SkillMeta('c#',         Icons.memory_rounded,           Color(0xFF9B4FCA)),
  ];

  _SkillMeta _metaFor(String skill) {
    final lower = skill.toLowerCase();
    for (final m in _categoryData) {
      if (lower.contains(m.keyword)) return m;
    }
    return const _SkillMeta('', Icons.star_rounded, _violet);
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _inputCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _inputCtrl.forward();
    });

    loadSkills();
  }

  @override
  void dispose() {
    skillController.dispose();
    _headerCtrl.dispose();
    _inputCtrl.dispose();
    for (final c in _chipCtrl) c.dispose();
    _addingCtrl?.dispose();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────
  Future<void> loadSkills() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await service.getStudentSkills(user.id);

    final loaded = data.map<String>((e) => e.toString()).toList();

    // Dispose old chip controllers
    for (final c in _chipCtrl) c.dispose();
    _chipCtrl.clear();

    for (int i = 0; i < loaded.length; i++) {
      _chipCtrl.add(AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 420),
      ));
    }

    setState(() => skills = loaded);

    // Stagger chip entrance
    for (int i = 0; i < _chipCtrl.length; i++) {
      await Future.delayed(Duration(milliseconds: 50 * i));
      if (mounted) _chipCtrl[i].forward();
    }
  }

  Future<void> addSkill() async {
  final user = supabase.auth.currentUser;

  if (user == null) {
    _snack("User not logged in");
    return;
  }

  if (skillController.text.trim().isEmpty) {
    _snack("Please enter a skill");
    return;
  }

  setState(() => isLoading = true);

  try {
    // ✅ Check if student already exists
    final existing = await supabase
        .from('students')
        .select('id')
        .eq('id', user.id)
        .maybeSingle();

    // ✅ Insert ONLY if not exists (avoid conflicts)
    if (existing == null) {
      await supabase.from('students').insert({
        "id": user.id,
        "email": user.email,
        "name": user.email,
        "department": "CSE",
        "year": 3,
      });
    }

    // ✅ Add skill
    await service.addSkill(
      user.id,
      skillController.text.trim(),
    );

    skillController.clear();

    // ✅ Refresh UI list
    await loadSkills();

    _snack("Skill added!");

  } catch (e) {
    _snack("Error: ${e.toString()}");
  }

  setState(() => isLoading = false);
}

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: _textPri)),
        backgroundColor: _cardBg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      appBar: _appBar(),
      body: Stack(
        children: [
          // Ambient blobs
          _blob(top: -120, left: -80,  color: _violet,    size: 340),
          _blob(bottom: 60, right: -100, color: _violetDim, size: 280),
          _blob(top: 380,  right: 20,  color: _mint,      size: 160),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderText(),
                _buildInputCard(),
                _buildSkillsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() => AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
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
              border: Border.all(color: Colors.white.withOpacity(0.07)),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: _textPri, size: 16),
          ),
        ),
        title: const Text(
          'MY SKILLS',
          style: TextStyle(
            color: _textPri,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 3.5,
          ),
        ),
        centerTitle: true,
      );

  // ── Header text ────────────────────────────────────────────────────────────
  Widget _buildHeaderText() {
    final anim = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.06), end: Offset.zero)
            .animate(anim),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _violet.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _violet.withOpacity(0.28)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: const BoxDecoration(
                            color: _violet, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        const Text('SKILL SET',
                            style: TextStyle(
                              color: _violet, fontSize: 10,
                              fontWeight: FontWeight.w700, letterSpacing: 1.5,
                            )),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _mint.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${skills.length} skills',
                      style: const TextStyle(
                        color: _mint, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Build Your\nSkill Profile',
                style: TextStyle(
                  color: _textPri, fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.2, letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Skills power your internship matches',
                style: TextStyle(color: _textMuted, fontSize: 13),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  // ── Input card ─────────────────────────────────────────────────────────────
  Widget _buildInputCard() {
    final anim = CurvedAnimation(parent: _inputCtrl, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(anim),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _cardBg.withOpacity(0.90),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _border),
                  boxShadow: [
                    BoxShadow(
                      color: _violet.withOpacity(0.07),
                      blurRadius: 30, spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: skillController,
                        style: const TextStyle(color: _textPri, fontSize: 15),
                        onSubmitted: (_) => isLoading ? null : addSkill(),
                        decoration: InputDecoration(
                          hintText: 'e.g. Flutter, Python, SQL…',
                          hintStyle: const TextStyle(color: _textMuted, fontSize: 14),
                          filled: true,
                          fillColor: _inputFill,
                          prefixIcon: const Icon(Icons.code_rounded,
                              color: _violet, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: _violet.withOpacity(0.50), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Add button
                    GestureDetector(
                      onTap: isLoading ? null : addSkill,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isLoading
                                ? [_violetDim, _violetDim]
                                : [_violet, _violetDim],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _violet.withOpacity(0.35),
                              blurRadius: 14, offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: isLoading
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.add_rounded,
                                  color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Skills section ─────────────────────────────────────────────────────────
  Widget _buildSkillsSection() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Your Skills',
                  style: TextStyle(
                    color: _textPri, fontSize: 17,
                    fontWeight: FontWeight.w700, letterSpacing: -0.2,
                  ),
                ),
                const Spacer(),
                if (skills.isNotEmpty)
                  Text(
                    '${skills.length} added',
                    style: const TextStyle(color: _textMuted, fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: skills.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: skills.length,
                      itemBuilder: (context, index) {
                        if (index >= _chipCtrl.length) {
                          return _buildSkillTile(skills[index], index);
                        }
                        final anim = CurvedAnimation(
                          parent: _chipCtrl[index],
                          curve: Curves.easeOutBack,
                        );
                        return FadeTransition(
                          opacity: CurvedAnimation(
                            parent: _chipCtrl[index],
                            curve: Curves.easeOut,
                          ),
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.05, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: _buildSkillTile(skills[index], index),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Skill tile ─────────────────────────────────────────────────────────────
  Widget _buildSkillTile(String skill, int index) {
    final meta = _metaFor(skill);
    final color = meta.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 8, offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.22)),
          ),
          child: Icon(meta.icon, color: color, size: 22),
        ),
        title: Text(
          skill,
          style: const TextStyle(
            color: _textPri, fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          _levelLabel(index),
          style: TextStyle(
            color: color.withOpacity(0.75),
            fontSize: 11, letterSpacing: 0.5,
          ),
        ),
        trailing: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: _mint.withOpacity(0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.check_rounded, color: _mint, size: 18),
        ),
      ),
    );
  }

  String _levelLabel(int index) {
    if (index < 2) return 'TOP SKILL';
    if (index < 5) return 'PROFICIENT';
    return 'FAMILIAR';
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: _violet.withOpacity(0.08),
              shape: BoxShape.circle,
              border: Border.all(color: _violet.withOpacity(0.20)),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: _violet, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            'No skills yet',
            style: TextStyle(
              color: _textPri, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add your first skill above\nto start matching with internships',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textMuted, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ── Ambient glow blob ──────────────────────────────────────────────────────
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
              colors: [color.withOpacity(0.09), Colors.transparent]),
          ),
        ),
      ),
    );
  }
}

// ── Data class for skill metadata ──────────────────────────────────────────────
class _SkillMeta {
  final String keyword;
  final IconData icon;
  final Color color;
  const _SkillMeta(this.keyword, this.icon, this.color);
}