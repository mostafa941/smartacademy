import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_evaluation_screen.dart';
import '../../../core/widgets/skeleton_loading.dart';

class TeacherHomeTab extends StatefulWidget {
  final String userId;
  final String userName;
  final String? filterCategory;

  const TeacherHomeTab({
    super.key,
    required this.userId,
    required this.userName,
    this.filterCategory,
  });

  @override
  State<TeacherHomeTab> createState() => _TeacherHomeTabState();
}

class _TeacherHomeTabState extends State<TeacherHomeTab> {
  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _students = [];
  String _searchQuery = '';
  RealtimeChannel? _studentsChannel;
  RealtimeChannel? _reportsChannel;

  // بيانات المدرس
  String _teacherSubject = 'غير محدد';
  String? _teacherAvatarUrl;

  @override
  void initState() {
    super.initState();
    _fetchTeacherInfo();
    _fetchStudents();
    _setupRealtimeListeners();
  }

  void _setupRealtimeListeners() {
    _studentsChannel = _supabase
        .channel('public:students_${widget.userId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'students',
          callback: (payload) {
            debugPrint('🔄 Student table changed. Refreshing list...');
            _fetchStudents(showLoader: false);
          },
        )
        .subscribe();

    _reportsChannel = _supabase
        .channel('public:daily_reports_${widget.userId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'daily_reports',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'teacher_id',
            value: widget.userId,
          ),
          callback: (payload) {
            debugPrint('🔄 Daily report changed. Refreshing attendance...');
            _fetchStudents(showLoader: false);
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    _studentsChannel?.unsubscribe();
    _reportsChannel?.unsubscribe();
    super.dispose();
  }

  Future<void> _fetchTeacherInfo() async {
    try {
      // جلب avatar_url من profiles
      final profileRes = await _supabase
          .from('profiles')
          .select('avatar_url')
          .eq('id', widget.userId)
          .maybeSingle();

      // جلب المادة من teacher_subjects
      final subjectRes = await _supabase
          .from('teacher_subjects')
          .select('subjects(name)')
          .eq('teacher_id', widget.userId);

      final List subjectList = subjectRes as List;
      final subjectNames = subjectList
          .map((s) => s['subjects']?['name']?.toString() ?? '')
          .where((n) => n.isNotEmpty)
          .toList();

      if (mounted) {
        setState(() {
          _teacherAvatarUrl = profileRes?['avatar_url'] as String?;
          _teacherSubject = subjectNames.isNotEmpty
              ? subjectNames.join(', ')
              : 'غير محدد';
        });
      }
    } catch (e) {
      debugPrint('Error fetching teacher info: $e');
    }
  }

  Future<void> _fetchStudents({bool showLoader = true}) async {
    if (showLoader) {
      setState(() => _isLoading = true);
    }
    try {
      final stagesRes = await _supabase
          .from('teacher_stages')
          .select('stages(name)')
          .eq('teacher_id', widget.userId);

      List<String> teacherStages = (stagesRes as List)
          .map((e) => e['stages']?['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();

      if (teacherStages.isEmpty) {
        if (mounted) {
          setState(() {
            _students = [];
            _isLoading = false;
          });
        }
        return;
      }

      if (widget.filterCategory != null && widget.filterCategory!.isNotEmpty) {
        if (teacherStages.contains(widget.filterCategory)) {
          teacherStages = [widget.filterCategory!];
        } else {
          teacherStages = [];
        }
      }

      if (teacherStages.isEmpty) {
        if (mounted) {
          setState(() {
            _students = [];
            _isLoading = false;
          });
        }
        return;
      }

      final studentsRes = await _supabase
          .from('students')
          .select('*')
          .filter('age_group', 'in', teacherStages);

      final List<Map<String, dynamic>> studentsData =
          List<Map<String, dynamic>>.from(studentsRes);

      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final startOfDayUtc =
          DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
      final endOfDayUtc = DateTime(now.year, now.month, now.day, 23, 59, 59, 999)
          .toUtc()
          .toIso8601String();

      final byReportDateRes = await _supabase
          .from('daily_reports')
          .select('*')
          .eq('teacher_id', widget.userId)
          .eq('report_date', todayStr);

      final byCreatedAtRes = await _supabase
          .from('daily_reports')
          .select('*')
          .eq('teacher_id', widget.userId)
          .gte('created_at', startOfDayUtc)
          .lte('created_at', endOfDayUtc);

      final Map<String, Map<String, dynamic>> mergedReports = {};
      for (final r in (byReportDateRes as List)) {
        final map = Map<String, dynamic>.from(r as Map);
        mergedReports[map['id'].toString()] = map;
      }
      for (final r in (byCreatedAtRes as List)) {
        final map = Map<String, dynamic>.from(r as Map);
        mergedReports[map['id'].toString()] = map;
      }
      final List<Map<String, dynamic>> todayReports =
          mergedReports.values.toList();

      for (final student in studentsData) {
        final studentIdStr = student['id']?.toString() ?? '';
        final report = todayReports
            .where((r) => (r['student_id']?.toString() ?? '') == studentIdStr)
            .toList();
        if (report.isNotEmpty) {
          report.sort(
            (a, b) => (a['created_at'] ?? '')
                .toString()
                .compareTo((b['created_at'] ?? '').toString()),
          );
          final latest = report.last;
          final status = latest['status']?.toString();
          final attendance = latest['attendance'];
          student['is_present'] = status == 'present' || attendance == true;
          student['is_evaluated'] = true;
        } else {
          student['is_present'] = false;
          student['is_evaluated'] = false;
        }
      }

      if (mounted) {
        setState(() {
          _students = studentsData;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching students: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredStudents {
    if (_searchQuery.trim().isEmpty) return _students;
    final q = _searchQuery.toLowerCase().trim();
    return _students.where((s) {
      final name = (s['full_name'] ?? '').toString().toLowerCase();
      return name.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF2A1B38);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final searchBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final hintColor = isDark
        ? Colors.white38
        : const Color(0xFF2A1B38).withOpacity(0.5);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: searchBg,
              borderRadius: BorderRadius.circular(24),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    textAlign: TextAlign.right,
                    style: TextStyle(color: textColor),
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'بحث عن اسم الطالب...',
                      hintStyle: TextStyle(
                        color: hintColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Icon(Icons.search, color: hintColor),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.filterCategory == null
                ? 'الطلاب - الفئة العمرية (جميع الفئات)'
                : 'الطلاب - الفئة العمرية (${widget.filterCategory})',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const SkeletonTeacherStudentsList(itemCount: 6)
                : _filteredStudents.isEmpty
                    ? Center(
                        child: Text(
                          'لا يوجد طلاب في هذه الفئة',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _filteredStudents.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final student = _filteredStudents[index];
                          final name = student['full_name'] ?? 'بدون اسم';
                          final category = student['age_group'] ?? '';
                          final initial =
                              name.isNotEmpty ? name[0] : '?';
                          final isEvaluated =
                              student['is_evaluated'] ?? false;
                          final isPresent = student['is_present'] ?? false;

                          return GestureDetector(
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StudentEvaluationScreen(
                                    studentId: student['id'].toString(),
                                    teacherId: widget.userId,
                                    studentName: name,
                                    category: category,
                                    initial: initial,
                                    photoUrl: student['photo_url'] as String?,
                                    teacherName: widget.userName,
                                    teacherAvatarUrl: _teacherAvatarUrl,
                                    teacherSubject: _teacherSubject,
                                  ),
                                ),
                              );
                              _fetchStudents(showLoader: false);
                            },
                            child: _buildStudentCard(
                              name: name,
                              category: category,
                              initial: initial,
                              photoUrl: student['photo_url'] as String?,
                              isEvaluated: isEvaluated,
                              isPresent: isPresent,
                              cardColor: cardColor,
                              textColor: textColor,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard({
    required String name,
    required String category,
    required String initial,
    String? photoUrl,
    required bool isEvaluated,
    required bool isPresent,
    required Color cardColor,
    required Color textColor,
  }) {
    final avatarBg = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFEEEEEE);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Status indicator (left side in RTL = visual right)
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: !isEvaluated
                  ? Colors.grey.shade400
                  : (isPresent ? Colors.green : Colors.red),
            ),
            child: Icon(
              !isEvaluated
                  ? Icons.horizontal_rule
                  : (isPresent ? Icons.check : Icons.close),
              color: Colors.white,
              size: 16,
            ),
          ),
          // Name and avatar (right side in RTL = visual left)
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'الفئة: $category',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 22,
                backgroundColor: avatarBg,
                backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                    ? CachedNetworkImageProvider(photoUrl)
                    : null,
                child: photoUrl == null || photoUrl.isEmpty
                    ? Text(
                        initial,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}