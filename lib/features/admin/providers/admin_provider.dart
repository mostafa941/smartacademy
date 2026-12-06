import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminProvider extends ChangeNotifier {
  AdminProvider({SupabaseClient? supabaseClient})
      : _supabaseOverride = supabaseClient;

  final SupabaseClient? _supabaseOverride;
  SupabaseClient get _supabase => _supabaseOverride ?? Supabase.instance.client;

  static const List<String> defaultAgeGroups = ['Baby Class', 'KG1', 'KG2'];
  List<String> _ageGroups = List<String>.from(defaultAgeGroups);

  /// All available age groups (defaults + Supabase `stages` + existing students/teachers).
  List<String> get ageGroups => List.unmodifiable(_ageGroups);

  // بيانات الأدمن (الاسم والوصف) للعرض في الـ Sidebar
  String _adminName = 'مدير النظام';
  String get adminName => _adminName;

  String _adminDescription = 'الأدمن الرئيسي';
  String get adminDescription => _adminDescription;

  // تحديث بيانات الأدمن (الاسم والوصف)
  void updateAdminSettings({required String name, required String description}) {
    _adminName = name.trim().isNotEmpty ? name.trim() : 'مدير النظام';
    _adminDescription = description.trim().isNotEmpty ? description.trim() : 'الأدمن الرئيسي';
    notifyListeners();
  }
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _teacherSearchQuery = '';
  String get teacherSearchQuery => _teacherSearchQuery;

  List<Map<String, dynamic>> _profiles = [];
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _teachers = [];
  List<Map<String, dynamic>> _dailyReports = [];

  // الطالب المنسق لعرض صفحة التفاصيل
  Map<String, dynamic>? _selectedStudent;
  Map<String, dynamic>? get selectedStudent => _selectedStudent;

  // المدرس المنسق لعرض صفحة التفاصيل
  Map<String, dynamic>? _selectedTeacher;
  Map<String, dynamic>? get selectedTeacher => _selectedTeacher;

  int teacherAttendanceCount = 0;
  int teacherStudentsCount = 0;
  List<String> teacherStagesList = [];

  List<Map<String, dynamic>> get students => _students;
  List<Map<String, dynamic>> get teachers => _teachers;

  // Getters مضافة لحل المشكلة وتوفير قائمة الطلاب مباشرة للـ Views
  List<Map<String, dynamic>> get studentsList => _students;
  List<Map<String, dynamic>> get teacherStudents => _students;

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setTeacherSearchQuery(String query) {
    _teacherSearchQuery = query;
    notifyListeners();
  }

  // اختيار/إلغاء اختيار الطالب لعرض شاشة الملف
  void selectStudent(Map<String, dynamic>? student) {
    _selectedStudent = student;
    notifyListeners();
  }

  // اختيار/إلغاء اختيار المدرس لعرض شاشة التفاصيل
  void selectTeacher(Map<String, dynamic> teacher) async {
    _selectedTeacher = teacher;
    notifyListeners();
    await fetchTeacherDetails(teacher['id'], teacher['age_group']);
  }

  void clearSelectedTeacher() {
    _selectedTeacher = null;
    notifyListeners();
  }

  // جلب تفاصيل المدرس (الحضور والطلاب والمراحل)
  Future<void> fetchTeacherDetails(String teacherId, String ageGroup) async {
    try {
      // 1. عدد أيام الحضور
      final attendanceRes = await _supabase
          .from('teacher_attendance')
          .select('id')
          .eq('teacher_id', teacherId);
      teacherAttendanceCount = (attendanceRes as List).length;

      // 2. معالجة المراحل المتعددة (مثل "KG1, KG2")
      List<String> stages = [];
      if (ageGroup.isNotEmpty && ageGroup != 'غير محدد') {
        stages = ageGroup
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }

      // 3. جلب قائمة المراحل المرتبطة بالمدرس من قاعدة البيانات
      final stagesRes = await _supabase
          .from('teacher_stages')
          .select('stages(name)')
          .eq('teacher_id', teacherId);

      teacherStagesList = (stagesRes as List)
          .map((e) => e['stages']?['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();

      if (teacherStagesList.isEmpty) {
        teacherStagesList = stages;
      }

      // 4. حساب عدد الطلاب الإجمالي المسجلين في أي من مراحل المدرس
      if (stages.isNotEmpty) {
        final studentsRes = await _supabase
            .from('students')
            .select('id')
            .filter('age_group', 'in', stages);
        teacherStudentsCount = (studentsRes as List).length;
      } else {
        teacherStudentsCount = 0;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching teacher details: $e');
    }
  }

  // حذف مدرس
  Future<bool> deleteTeacher(String teacherId) async {
    try {
      await _supabase.from('profiles').delete().eq('id', teacherId);
      clearSelectedTeacher();
      await fetchDashboardData();
      return true;
    } catch (e) {
      debugPrint('Error deleting teacher: $e');
      return false;
    }
  }

  List<Map<String, dynamic>> get filteredStudents {
    if (_searchQuery.trim().isEmpty) return _students;
    final q = _searchQuery.toLowerCase().trim();
    return _students.where((s) {
      final name = (s['full_name'] ?? '').toString().toLowerCase();
      final phone = (s['parent_phone'] ?? '').toString().toLowerCase();
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  // قائمة المدرسين المفلترة للبحث
  List<Map<String, dynamic>> get filteredTeachers {
    if (_teacherSearchQuery.trim().isEmpty) return _teachers;
    final q = _teacherSearchQuery.toLowerCase().trim();
    return _teachers.where((t) {
      final name = (t['full_name'] ?? '').toString().toLowerCase();
      final subject = (t['subject'] ?? '').toString().toLowerCase();
      final phone = (t['phone'] ?? '').toString().toLowerCase();
      final ageGroup = (t['age_group'] ?? '').toString().toLowerCase();
      return name.contains(q) ||
          subject.contains(q) ||
          phone.contains(q) ||
          ageGroup.contains(q);
    }).toList();
  }

  Future<void> fetchDashboardData() async {
    _setLoading(true);
    try {
      // 1. جلب بيانات المستخدمين الأساسية
      final profilesRes = await _supabase.from('profiles').select();
      _profiles = List<Map<String, dynamic>>.from(profilesRes);

      // 2. جلب المدرسين بالتكامل مع teacher_stages و teacher_subjects و stages و subjects
      final teachersRes = await _supabase.from('profiles').select('''
        id,
        full_name,
        phone,
        avatar_url,
        teacher_stages (
          stages ( name )
        ),
        teacher_subjects (
          subjects ( name )
        )
      ''').eq('role', 'teacher');

      _teachers = List<Map<String, dynamic>>.from(teachersRes).map((t) {
        final List stagesList = (t['teacher_stages'] as List?) ?? [];
        final List<String> stageNames = stagesList
            .map((s) => s['stages']?['name']?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();

        final List subjectsList = (t['teacher_subjects'] as List?) ?? [];
        final List<String> subjectNames = subjectsList
            .map((s) => s['subjects']?['name']?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();

        return {
          'id': t['id'],
          'full_name': t['full_name'] ?? '',
          'phone': t['phone'] ?? '',
          'avatar_url': t['avatar_url'],
          'age_group': stageNames.isNotEmpty ? stageNames.join(', ') : 'غير محدد',
          'subject': subjectNames.isNotEmpty ? subjectNames.join(', ') : 'غير محدد',
        };
      }).toList();

      // 3. جلب الطلاب والتقارير اليومية والمراحل التعليمية
      final studentsRes = await _supabase.from('students').select('*');
      _students = List<Map<String, dynamic>>.from(studentsRes);

      final reportsRes = await _supabase.from('daily_reports').select();
      _dailyReports = List<Map<String, dynamic>>.from(reportsRes);

      List<String> dbStageNames = [];
      try {
        final stagesRes = await _supabase.from('stages').select('name');
        dbStageNames = List<Map<String, dynamic>>.from(stagesRes)
            .map((s) => s['name']?.toString().trim() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();
      } catch (e) {
        debugPrint('Error fetching stages: $e');
      }
      _rebuildAgeGroups(dbStageNames);

      if (_selectedStudent != null) {
        final updated =
            _students.where((s) => s['id'] == _selectedStudent!['id']).toList();
        if (updated.isNotEmpty) {
          _selectedStudent = updated.first;
        } else {
          _selectedStudent = null;
        }
      }
    } catch (e) {
      debugPrint('Error fetching data: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Resolves [rawName] to a matching canonical existing age group (case-insensitive)
  /// or returns the trimmed string when it represents a new custom age group.
  String resolveAgeGroupName(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return '';
    for (final existing in _ageGroups) {
      if (existing.toLowerCase() == trimmed.toLowerCase()) {
        return existing;
      }
    }
    return trimmed;
  }

  void _registerAgeGroupLocally(String rawName) {
    final resolved = resolveAgeGroupName(rawName);
    if (resolved.isNotEmpty && !_ageGroups.contains(resolved)) {
      _ageGroups.add(resolved);
    }
  }

  void _rebuildAgeGroups(Iterable<String> dbStages) {
    final rebuilt = <String>[];
    final seenLower = <String>{};

    void addCandidate(String raw) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty || trimmed == 'غير محدد') return;
      if (seenLower.add(trimmed.toLowerCase())) {
        rebuilt.add(trimmed);
      }
    }

    for (final stage in defaultAgeGroups) {
      addCandidate(stage);
    }
    for (final stage in dbStages) {
      addCandidate(stage);
    }
    for (final student in _students) {
      addCandidate((student['age_group'] ?? '').toString());
    }
    for (final teacher in _teachers) {
      final raw = (teacher['age_group'] ?? '').toString();
      for (final part in raw.split(',')) {
        addCandidate(part);
      }
    }

    _ageGroups = rebuilt;
  }

  Future<dynamic> _getOrCreateStageId(String stageName) async {
    final resolved = resolveAgeGroupName(stageName);
    if (resolved.isEmpty) return null;
    _registerAgeGroupLocally(resolved);

    final stageRes = await _supabase
        .from('stages')
        .select('id')
        .eq('name', resolved)
        .maybeSingle();

    if (stageRes != null) {
      return stageRes['id'];
    }

    try {
      final newStage = await _supabase
          .from('stages')
          .insert({'name': resolved})
          .select()
          .single();
      return newStage['id'];
    } catch (_) {
      final retryRes = await _supabase
          .from('stages')
          .select('id')
          .eq('name', resolved)
          .maybeSingle();
      if (retryRes != null) return retryRes['id'];
      rethrow;
    }
  }

  Future<dynamic> _getOrCreateSubjectId(String subjectName) async {
    final trimmed = subjectName.trim();
    if (trimmed.isEmpty) return null;

    final subjectRes = await _supabase
        .from('subjects')
        .select('id')
        .eq('name', trimmed)
        .maybeSingle();

    if (subjectRes != null) {
      return subjectRes['id'];
    }

    final newSubject = await _supabase
        .from('subjects')
        .insert({'name': trimmed})
        .select()
        .single();
    return newSubject['id'];
  }

  // إضافة مدرس مع دعم استقبال قائمة بالمراحل التعليمية Multiple Age Groups
  Future<bool> addTeacher({
    required String fullName,
    required String phone,
    required String subject,
    required List<String> ageGroups,
  }) async {
    try {
      final profileRes = await _supabase
          .from('profiles')
          .insert({
            'full_name': fullName,
            'phone': phone,
            'role': 'teacher',
          })
          .select()
          .single();

      final String teacherId = profileRes['id'];

      // تكرار على كل مرحلة في القائمة وإضافتها لجدول teacher_stages
      for (final ageGroup in ageGroups) {
        final stageId = await _getOrCreateStageId(ageGroup);
        if (stageId != null) {
          await _supabase.from('teacher_stages').insert({
            'teacher_id': teacherId,
            'stage_id': stageId,
          });
        }
      }

      final subjectId = await _getOrCreateSubjectId(subject);
      if (subjectId != null) {
        await _supabase.from('teacher_subjects').insert({
          'teacher_id': teacherId,
          'subject_id': subjectId,
        });
      }

      await fetchDashboardData();
      return true;
    } catch (e) {
      debugPrint('Error adding teacher: $e');
      return false;
    }
  }

  // تعديل بيانات المدرس (الاسم، الهاتف، المادة، والمراحل التعليمية)
  Future<bool> updateTeacher({
    required String teacherId,
    required String fullName,
    required String phone,
    required String subject,
    required List<String> ageGroups,
  }) async {
    try {
      // 1. تحديث الاسم ورقم الهاتف في جدول profiles
      await _supabase.from('profiles').update({
        'full_name': fullName,
        'phone': phone,
      }).eq('id', teacherId);

      // 2. تحديث المراحل التعليمية (حذف القديمة ثم إضافة الجديدة)
      await _supabase.from('teacher_stages').delete().eq('teacher_id', teacherId);

      for (final ageGroup in ageGroups) {
        final stageId = await _getOrCreateStageId(ageGroup);
        if (stageId != null) {
          await _supabase.from('teacher_stages').insert({
            'teacher_id': teacherId,
            'stage_id': stageId,
          });
        }
      }

      // 3. تحديث المادة الدراسية (حذف القديمة ثم إضافة الجديدة)
      await _supabase.from('teacher_subjects').delete().eq('teacher_id', teacherId);

      final subjectId = await _getOrCreateSubjectId(subject);
      if (subjectId != null) {
        await _supabase.from('teacher_subjects').insert({
          'teacher_id': teacherId,
          'subject_id': subjectId,
        });
      }

      await fetchDashboardData();
      return true;
    } catch (e) {
      debugPrint('Error updating teacher: $e');
      return false;
    }
  }

  int getStudentPresentCount(dynamic studentId) {
    return _dailyReports
        .where((r) =>
            r['student_id'] == studentId &&
            (r['status'] == 'present' || r['attendance'] == true))
        .length;
  }

  int getStudentAbsentCount(dynamic studentId) {
    return _dailyReports
        .where((r) =>
            r['student_id'] == studentId &&
            (r['status'] == 'absent' || r['attendance'] == false))
        .length;
  }

  String getStudentLatestNote(dynamic studentId) {
    final studentReports = _dailyReports
        .where((r) =>
            r['student_id'] == studentId &&
            r['note'] != null &&
            r['note'].toString().trim().isNotEmpty)
        .toList();

    if (studentReports.isEmpty) return 'لا يوجد';
    return studentReports.last['note'].toString();
  }

  /// جلب تقييمات وملاحظات جميع المدرسين لهذا الطالب بالتكامل مع بيانات المدرس والمادة
  List<Map<String, dynamic>> getStudentTeacherEvaluations(dynamic studentId) {
    final studentReports = _dailyReports
        .where((r) => r['student_id'] == studentId)
        .toList();

    // فرز من الأحدث إلى الأقدم
    studentReports.sort((a, b) {
      final dateA = (a['report_date'] ?? a['date'] ?? a['created_at'] ?? '').toString();
      final dateB = (b['report_date'] ?? b['date'] ?? b['created_at'] ?? '').toString();
      return dateB.compareTo(dateA);
    });

    final List<Map<String, dynamic>> evaluations = [];

    for (final report in studentReports) {
      final teacherId = report['teacher_id'];
      final teacher = _teachers.firstWhere(
        (t) => t['id'] == teacherId,
        orElse: () => <String, dynamic>{},
      );

      final String teacherName = (teacher['full_name'] ?? 'مدرس غير محدد').toString();
      final String? avatarUrl = teacher['avatar_url']?.toString();
      final String subject = (teacher['subject'] ?? 'غير محدد').toString();
      final String note = (report['note'] ?? '').toString().trim();
      final int stars = report['stars'] is int
          ? report['stars']
          : int.tryParse(report['stars']?.toString() ?? '0') ?? 0;
      final String date = (report['report_date'] ?? report['date'] ?? report['created_at'] ?? '')
          .toString()
          .split('T')
          .first;
      final bool isPresent = report['attendance'] == true || report['status'] == 'present';

      evaluations.add({
        'report_id': report['id'],
        'teacher_id': teacherId,
        'teacher_name': teacherName,
        'teacher_avatar': avatarUrl,
        'subject': subject,
        'note': note.isNotEmpty ? note : 'بدون ملاحظات',
        'stars': stars,
        'date': date,
        'is_present': isPresent,
        'ate_meal': report['ate_meal'],
        'took_break': report['took_break'],
        'raw': report,
      });
    }

    return evaluations;
  }

  /// تحديث وجلب أحدث تقييمات الطالب من السيرفر مباشرة
  Future<List<Map<String, dynamic>>> fetchStudentEvaluations(dynamic studentId) async {
    try {
      final reportsRes = await _supabase
          .from('daily_reports')
          .select()
          .eq('student_id', studentId)
          .order('created_at', ascending: false);

      _dailyReports.removeWhere((r) => r['student_id'] == studentId);
      _dailyReports.addAll(List<Map<String, dynamic>>.from(reportsRes));
      notifyListeners();
      return getStudentTeacherEvaluations(studentId);
    } catch (e) {
      debugPrint('Error fetching student evaluations: $e');
      return getStudentTeacherEvaluations(studentId);
    }
  }

  String getStudentAttendanceRate(dynamic studentId) {
    if (_dailyReports.isEmpty) return '0%';

    final studentReports =
        _dailyReports.where((r) => r['student_id'] == studentId).toList();

    if (studentReports.isEmpty) return '0%';

    final presentCount = studentReports
        .where((r) => r['status'] == 'present' || r['attendance'] == true)
        .length;

    final double rate = (presentCount / studentReports.length) * 100;
    return '${rate.toStringAsFixed(0)}%';
  }

  String get attendancePercentage {
    if (_dailyReports.isEmpty) return '0%';
    final presentCount = _dailyReports
        .where((r) => r['status'] == 'present' || r['attendance'] == true)
        .length;
    final double rate = (presentCount / _dailyReports.length) * 100;
    return '${rate.toStringAsFixed(0)}%';
  }

  Future<bool> addStudent({
    required String fullName,
    required String parentPhone,
    required String ageGroup,
  }) async {
    try {
      final trimmedName = fullName.trim();
      final trimmedPhone = parentPhone.trim();
      final resolvedAgeGroup = resolveAgeGroupName(ageGroup);
      if (trimmedName.isEmpty || resolvedAgeGroup.isEmpty) {
        return false;
      }

      // 1. إضافة الطالب واسترجاع بياناته
      final studentRes = await _supabase.from('students').insert({
        'full_name': trimmedName,
        'parent_phone': trimmedPhone,
        'age_group': resolvedAgeGroup,
      }).select().single();

      final studentId = studentRes['id'];
      _registerAgeGroupLocally(resolvedAgeGroup);

      // 2. جلب أو إنشاء المرحلة في جدول stages للحصول على stage_id
      dynamic stageId;
      try {
        stageId = await _getOrCreateStageId(resolvedAgeGroup);
      } catch (stageErr) {
        debugPrint('Error ensuring stage in DB: $stageErr');
      }

      if (stageId != null) {
        // 3. جلب المعلمين المرتبطين بهذه المرحلة مباشرة من teacher_stages
        final teacherStagesRes = await _supabase
            .from('teacher_stages')
            .select('teacher_id')
            .eq('stage_id', stageId);

        final List<String> teacherIds = (teacherStagesRes as List)
            .map((e) => e['teacher_id'].toString())
            .toList();

        if (teacherIds.isNotEmpty) {
          // 4. إنشاء إشعارات لهؤلاء المعلمين في Supabase
          final notificationsToInsert = teacherIds.map((teacherId) {
            return {
              'teacher_id': teacherId,
              'title': 'طالب جديد',
              'body': 'تم إضافة الطالب $trimmedName إلى مرحلة $resolvedAgeGroup',
              'student_id': studentId,
              'is_read': false,
            };
          }).toList();

          await _supabase.from('notifications').insert(notificationsToInsert);
          debugPrint('Notifications sent to ${teacherIds.length} teachers for: $trimmedName');

          // 5. إرسال Push Notification عبر OneSignal (REST API) - اختياري
          const String oneSignalAppId = "YOUR_ONESIGNAL_APP_ID";
          const String restApiKey = "YOUR_ONESIGNAL_REST_API_KEY";

          if (oneSignalAppId != "YOUR_ONESIGNAL_APP_ID") {
            try {
              await http.post(
                Uri.parse('https://onesignal.com/api/v1/notifications'),
                headers: {
                  'Content-Type': 'application/json; charset=utf-8',
                  'Authorization': 'Basic $restApiKey',
                },
                body: jsonEncode({
                  'app_id': oneSignalAppId,
                  'include_external_user_ids': teacherIds,
                  'channel_for_external_user_ids': 'push',
                  'headings': {'en': 'طالب جديد', 'ar': 'طالب جديد'},
                  'contents': {
                    'en': 'تم إضافة الطالب $trimmedName إلى مرحلة $resolvedAgeGroup',
                    'ar': 'تم إضافة الطالب $trimmedName إلى مرحلة $resolvedAgeGroup',
                  },
                }),
              );
            } catch (pushErr) {
              debugPrint('Error sending OneSignal push: $pushErr');
            }
          }
        } else {
          debugPrint('No teachers found for stage: $resolvedAgeGroup');
        }
      } else {
        debugPrint('Stage not found in DB: $resolvedAgeGroup — no notifications sent');
      }

      await fetchDashboardData();
      return true;
    } catch (e) {
      debugPrint('Error adding student: $e');
      return false;
    }
  }


  Future<bool> updateStudent({
    required dynamic id,
    required String fullName,
    required String parentPhone,
    required String ageGroup,
  }) async {
    try {
      final trimmedName = fullName.trim();
      final trimmedPhone = parentPhone.trim();
      final resolvedAgeGroup = resolveAgeGroupName(ageGroup);
      if (trimmedName.isEmpty || resolvedAgeGroup.isEmpty) {
        return false;
      }

      await _supabase.from('students').update({
        'full_name': trimmedName,
        'parent_phone': trimmedPhone,
        'age_group': resolvedAgeGroup,
      }).eq('id', id);

      _registerAgeGroupLocally(resolvedAgeGroup);
      try {
        await _getOrCreateStageId(resolvedAgeGroup);
      } catch (stageErr) {
        debugPrint('Error ensuring stage in DB on update: $stageErr');
      }

      await fetchDashboardData();
      return true;
    } catch (e) {
      debugPrint('Error updating student: $e');
      return false;
    }
  }

  Future<bool> deleteStudent(dynamic id) async {
    try {
      await _supabase.from('students').delete().eq('id', id);
      _selectedStudent = null;
      await fetchDashboardData();
      return true;
    } catch (e) {
      debugPrint('Error deleting student: $e');
      return false;
    }
  }

  int get totalStudents => _students.length;
  int get totalTeachers => _teachers.length;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}