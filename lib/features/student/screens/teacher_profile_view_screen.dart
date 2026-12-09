import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../widgets/teacher_avatar_widget.dart';

/// Loaded public profile details for a teacher shown to students.
class TeacherProfileDetails {
  final String name;
  final String? photoUrl;
  final String description;
  final List<String> stages;
  final List<String> subjects;

  const TeacherProfileDetails({
    required this.name,
    this.photoUrl,
    required this.description,
    required this.stages,
    this.subjects = const [],
  });

  int get stagesCount => stages.length;
}

/// Public profile screen opened when a student taps on a teacher's photo.
class TeacherPublicProfileScreen extends StatefulWidget {
  final String? teacherId;
  final String? teacherName;
  final String? teacherPhotoUrl;
  final String? subject;
  final Future<TeacherProfileDetails> Function()? loader;

  const TeacherPublicProfileScreen({
    super.key,
    this.teacherId,
    this.teacherName,
    this.teacherPhotoUrl,
    this.subject,
    this.loader,
  });

  @override
  State<TeacherPublicProfileScreen> createState() =>
      _TeacherPublicProfileScreenState();
}

class _TeacherPublicProfileScreenState
    extends State<TeacherPublicProfileScreen> {
  bool _isLoading = true;
  TeacherProfileDetails? _details;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() => _isLoading = true);

    TeacherProfileDetails result;
    if (widget.loader != null) {
      try {
        result = await widget.loader!();
      } catch (_) {
        result = _fallbackDetails();
      }
    } else {
      result = await _loadFromSupabase();
    }

    if (!mounted) return;
    setState(() {
      _details = result;
      _isLoading = false;
    });
  }

  TeacherProfileDetails _fallbackDetails() {
    final fallbackName = (widget.teacherName ?? '').trim().isNotEmpty
        ? widget.teacherName!.trim()
        : 'المدرس';
    final fallbackSubject = (widget.subject ?? '').trim();
    return TeacherProfileDetails(
      name: fallbackName,
      photoUrl: widget.teacherPhotoUrl,
      description: '',
      stages: const [],
      subjects: fallbackSubject.isNotEmpty &&
              fallbackSubject != 'يومي' &&
              fallbackSubject != 'أسبوعي'
          ? [fallbackSubject]
          : const [],
    );
  }

  Future<TeacherProfileDetails> _loadFromSupabase() async {
    String? resolvedId = widget.teacherId?.trim();
    String name = (widget.teacherName ?? '').trim().isNotEmpty
        ? widget.teacherName!.trim()
        : 'المدرس';
    String? photoUrl = widget.teacherPhotoUrl;
    String description = '';
    final List<String> stages = [];
    final List<String> subjects = [];

    try {
      final supabase = Supabase.instance.client;
      Map<String, dynamic>? profile;

      if (resolvedId != null && resolvedId.isNotEmpty) {
        profile = await supabase
            .from('profiles')
            .select('id, full_name, avatar_url, description')
            .eq('id', resolvedId)
            .maybeSingle();
      } else if (name != 'المدرس') {
        final res = await supabase
            .from('profiles')
            .select('id, full_name, avatar_url, description')
            .eq('full_name', name)
            .eq('role', 'teacher')
            .limit(1);
        final list = res as List;
        if (list.isNotEmpty) {
          profile = Map<String, dynamic>.from(list.first as Map);
          resolvedId = profile['id']?.toString().trim();
        }
      }

      if (profile != null) {
        final dbName = profile['full_name']?.toString().trim() ?? '';
        final dbAvatar = profile['avatar_url']?.toString().trim() ?? '';
        final dbDesc = profile['description']?.toString().trim() ?? '';
        if (dbName.isNotEmpty) name = dbName;
        if (dbAvatar.isNotEmpty) photoUrl = dbAvatar;
        description = dbDesc;
      }

      if (resolvedId != null && resolvedId.isNotEmpty) {
        try {
          final stagesRes = await supabase
              .from('teacher_stages')
              .select('stages(name)')
              .eq('teacher_id', resolvedId);
          for (final item in (stagesRes as List)) {
            final stageName =
                item['stages']?['name']?.toString().trim() ?? '';
            if (stageName.isNotEmpty && !stages.contains(stageName)) {
              stages.add(stageName);
            }
          }
        } catch (e) {
          debugPrint('Error fetching teacher stages: $e');
        }

        try {
          final subjectsRes = await supabase
              .from('teacher_subjects')
              .select('subjects(name)')
              .eq('teacher_id', resolvedId);
          for (final item in (subjectsRes as List)) {
            final subjectName =
                item['subjects']?['name']?.toString().trim() ?? '';
            if (subjectName.isNotEmpty && !subjects.contains(subjectName)) {
              subjects.add(subjectName);
            }
          }
        } catch (e) {
          debugPrint('Error fetching teacher subjects: $e');
        }
      }
    } catch (e) {
      debugPrint('Error loading teacher public profile: $e');
    }

    if (subjects.isEmpty) {
      final fallbackSubject = (widget.subject ?? '').trim();
      if (fallbackSubject.isNotEmpty &&
          fallbackSubject != 'يومي' &&
          fallbackSubject != 'أسبوعي') {
        subjects.add(fallbackSubject);
      }
    }

    return TeacherProfileDetails(
      name: name,
      photoUrl: photoUrl,
      description: description,
      stages: stages,
      subjects: subjects,
    );
  }

  String _formatStagesCountLabel(int count) {
    if (count == 0) return 'لا توجد فئات مسجلة';
    if (count == 1) return 'فئة واحدة';
    if (count == 2) return 'فئتان';
    if (count <= 10) return '$count فئات';
    return '$count فئة';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black : const Color(0xFFE6E6FA);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF2A1B38);
    const accentColor = Color(0xFF724F96);

    final details = _details ?? _fallbackDetails();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: textColor),
          title: Text(
            'ملف المدرس',
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SafeArea(
          child: _isLoading
              ? const SkeletonTeacherPublicProfileLoading()
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Teacher photo & name card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Column(
                          children: [
                            TeacherAvatarWidget(
                              name: details.name,
                              photoUrl: details.photoUrl,
                              size: 112,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              details.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (details.subjects.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'معلم ${details.subjects.join(' • ')}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: accentColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Subject card ("بيدرس مادة ايه")
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: accentColor.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.menu_book_rounded,
                                      color: accentColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      'المادة الدراسية',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  details.subjects.isNotEmpty
                                      ? details.subjects.join(' • ')
                                      : 'غير محددة',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: accentColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Stages count card ("بيدرس كام فئه")
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: accentColor.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.groups_rounded,
                                          color: accentColor,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          'عدد الفئات التي يدرسها',
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentColor,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    _formatStagesCountLabel(
                                      details.stagesCount,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (details.stages.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Divider(
                                color: Colors.grey.withValues(alpha: 0.2),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: details.stages.map((stage) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF2A2A2A)
                                          : const Color(0xFFE6E6FA),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      stage,
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white
                                            : accentColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Teacher description card ("الوصف بتاعه")
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.description_rounded,
                                    color: accentColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'نبذة عن المدرس',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF2A2A2A)
                                    : const Color(0xFFF8F5FF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                details.description.trim().isNotEmpty
                                    ? details.description.trim()
                                    : 'لم يضف المدرس وصفاً بعد',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: details.description.trim().isNotEmpty
                                      ? textColor
                                      : Colors.grey,
                                  fontSize: 14,
                                  height: 1.6,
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
    );
  }
}
