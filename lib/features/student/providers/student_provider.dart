import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/student_model.dart';
import '../models/daily_report_model.dart';
import '../models/weekly_report_model.dart';
import '../models/supervisor_review_model.dart';

class StudentProvider extends ChangeNotifier {
  StudentProvider({SupabaseClient? supabaseClient})
      : _supabaseOverride = supabaseClient;

  final SupabaseClient? _supabaseOverride;
  SupabaseClient get _supabase => _supabaseOverride ?? Supabase.instance.client;

  StudentModel? student;
  DailyReportModel? dailyReport;
  List<DailyReportModel> dailyReports = [];
  WeeklyReportModel? weeklyReport;
  List<SupervisorReviewModel> todayReviews = [];

  // ── Weekly reports list (for student weekly view) ──
  List<WeeklyReportModel> weeklyReports = [];
  bool isLoadingWeekly = false;

  bool isLoading = false;
  String? errorMessage;

  DateTime selectedDate = DateTime.now();

  // ── Week/Year selection for weekly view ──
  int selectedWeek = _getCurrentWeekNumber();
  int selectedYear = DateTime.now().year;

  static int _getCurrentWeekNumber() {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final diff = now.difference(startOfYear);
    return ((diff.inDays + startOfYear.weekday) / 7).ceil();
  }

  RealtimeChannel? _dailyReportsChannel;
  RealtimeChannel? _supervisorReviewsChannel;
  RealtimeChannel? _weeklyEvaluationsChannel;

  Future<void> fetchStudentData(String identifier,
      {bool isParentPhone = true}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // 1. Fetch Student Info
      final studentRes = await _supabase
          .from('students')
          .select()
          .eq(isParentPhone ? 'parent_phone' : 'id', identifier)
          .maybeSingle();

      if (studentRes == null) {
        errorMessage = 'لم يتم العثور على بيانات الطالب.';
        isLoading = false;
        notifyListeners();
        return;
      }

      student = StudentModel.fromJson(studentRes);

      // Setup realtime after student is loaded
      _setupRealtime();

      // Fetch other data based on student.id and selectedDate
      await fetchReportsForDate(selectedDate);
    } catch (e) {
      errorMessage = 'حدث خطأ أثناء جلب البيانات: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _setupRealtime() {
    if (student == null) return;

    // Unsubscribe old channels
    _dailyReportsChannel?.unsubscribe();
    _supervisorReviewsChannel?.unsubscribe();
    _weeklyEvaluationsChannel?.unsubscribe();

    final studentId = student!.id;

    // Listen to daily_reports changes for this student
    _dailyReportsChannel = _supabase
        .channel('daily_reports_student_$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'daily_reports',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: studentId,
          ),
          callback: (payload) {
            debugPrint('🔄 Daily report changed. Refreshing...');
            fetchReportsForDate(selectedDate);
          },
        )
        .subscribe();

    // Listen to student_reviews changes for this student
    _supervisorReviewsChannel = _supabase
        .channel('student_reviews_student_$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'student_reviews',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: studentId,
          ),
          callback: (payload) {
            debugPrint('🔄 Supervisor review changed. Refreshing...');
            fetchReportsForDate(selectedDate);
          },
        )
        .subscribe();

    // Listen to weekly_evaluations changes for this student
    _weeklyEvaluationsChannel = _supabase
        .channel('weekly_evaluations_student_$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'weekly_evaluations',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: studentId,
          ),
          callback: (payload) {
            debugPrint('🔄 Weekly evaluation changed. Refreshing...');
            fetchReportsForDate(selectedDate);
            fetchWeeklyReports(selectedWeek, selectedYear);
          },
        )
        .subscribe();
  }

  Future<List<Map<String, dynamic>>> _enrichRowsWithTeacherInfo(
    List<dynamic> rows, {
    required String defaultSubject,
  }) async {
    final Map<String, Map<String, String?>> profileCache = {};
    final Map<String, Map<String, String?>> nameLookupCache = {};
    final List<Map<String, dynamic>> enriched = [];

    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw as Map);
      String? tId = row['teacher_id']?.toString().trim();
      String? tName = row['teacher_name']?.toString().trim();
      String? tPhoto = row['teacher_photo_url']?.toString().trim();
      String? tSubject =
          row['subject']?.toString().trim() ?? row['category']?.toString().trim();

      if (tId != null && tId.isNotEmpty) {
        Map<String, String?> cached;
        if (profileCache.containsKey(tId)) {
          cached = profileCache[tId]!;
        } else {
          String? fetchedName;
          String? fetchedPhoto;
          String? fetchedSubject;

          try {
            final p = await _supabase
                .from('profiles')
                .select('full_name, avatar_url')
                .eq('id', tId)
                .maybeSingle();
            if (p != null) {
              fetchedName = p['full_name']?.toString().trim();
              fetchedPhoto = p['avatar_url']?.toString().trim();
            }
          } catch (_) {}

          try {
            final subjectRes = await _supabase
                .from('teacher_subjects')
                .select('subjects(name)')
                .eq('teacher_id', tId);
            final names = (subjectRes as List)
                .map((e) => e['subjects']?['name']?.toString().trim() ?? '')
                .where((n) => n.isNotEmpty)
                .toList();
            if (names.isNotEmpty) {
              fetchedSubject = names.join('، ');
            }
          } catch (_) {}

          if (fetchedName == null ||
              fetchedName.isEmpty ||
              fetchedSubject == null ||
              fetchedSubject.isEmpty) {
            // Note: Subject comes from teacher_subjects; name comes from profiles.
          }

          cached = {
            'name': fetchedName,
            'photo': fetchedPhoto,
            'subject': fetchedSubject,
          };
          profileCache[tId] = cached;
        }

        if (cached['name'] != null && cached['name']!.isNotEmpty) {
          tName = cached['name'];
        }
        if (cached['photo'] != null && cached['photo']!.isNotEmpty) {
          tPhoto = cached['photo'];
        }
        if (tSubject == null || tSubject.isEmpty) {
          tSubject = cached['subject'];
        }
      } else if (tName != null && tName.isNotEmpty && tName != 'المدرس') {
        Map<String, String?> cached;
        if (nameLookupCache.containsKey(tName)) {
          cached = nameLookupCache[tName]!;
        } else {
          String? resolvedId;
          String? resolvedPhoto;
          try {
            final res = await _supabase
                .from('profiles')
                .select('id, avatar_url')
                .eq('full_name', tName)
                .eq('role', 'teacher')
                .limit(1);
            final list = res as List;
            if (list.isNotEmpty) {
              resolvedId = list.first['id']?.toString().trim();
              resolvedPhoto = list.first['avatar_url']?.toString().trim();
            }
          } catch (_) {}
          cached = {'id': resolvedId, 'photo': resolvedPhoto};
          nameLookupCache[tName] = cached;
        }

        if (cached['id'] != null && cached['id']!.isNotEmpty) {
          tId = cached['id'];
        }
        if (cached['photo'] != null && cached['photo']!.isNotEmpty) {
          tPhoto = cached['photo'];
        }
      }

      row['teacher_id'] = tId;
      row['teacher_name'] =
          (tName != null && tName.isNotEmpty) ? tName : 'المدرس';
      row['teacher_photo_url'] =
          (tPhoto != null && tPhoto.isNotEmpty) ? tPhoto : null;
      row['subject'] =
          (tSubject != null && tSubject.isNotEmpty) ? tSubject : defaultSubject;
      enriched.add(row);
    }

    return enriched;
  }

  Future<void> fetchReportsForDate(DateTime date) async {
    if (student == null) return;

    selectedDate = date;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final String dateString =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      final startOfDayUtc =
          DateTime(date.year, date.month, date.day).toUtc().toIso8601String();
      final endOfDayUtc =
          DateTime(date.year, date.month, date.day, 23, 59, 59, 999)
              .toUtc()
              .toIso8601String();

      // 2. Fetch All Daily Reports
      List<dynamic> dailyResList = [];
      try {
        dailyResList = await _supabase
            .from('daily_reports')
            .select()
            .eq('student_id', student!.id)
            .eq('report_date', dateString)
            .order('created_at', ascending: false);
      } catch (_) {}

      if (dailyResList.isEmpty) {
        try {
          dailyResList = await _supabase
              .from('daily_reports')
              .select()
              .eq('student_id', student!.id)
              .gte('created_at', startOfDayUtc)
              .lte('created_at', endOfDayUtc)
              .order('created_at', ascending: false);
        } catch (_) {}
      }

      final enrichedDaily = await _enrichRowsWithTeacherInfo(
        dailyResList,
        defaultSubject: 'يومي',
      );
      dailyReports =
          enrichedDaily.map((r) => DailyReportModel.fromJson(r)).toList();
      dailyReport = dailyReports.isNotEmpty ? dailyReports.first : null;

      // 3. Fetch Supervisor Reviews - try by review_date, then created_at
      List supervisorRes = [];
      try {
        supervisorRes = await _supabase
            .from('student_reviews')
            .select()
            .eq('student_id', student!.id)
            .eq('review_date', dateString);
      } catch (_) {}

      // Fallback by created_at
      if (supervisorRes.isEmpty) {
        try {
          supervisorRes = await _supabase
              .from('student_reviews')
              .select()
              .eq('student_id', student!.id)
              .gte('created_at', '${dateString}T00:00:00')
              .lte('created_at', '${dateString}T23:59:59');
        } catch (_) {}
      }

      final enrichedReviews = await _enrichRowsWithTeacherInfo(
        supervisorRes,
        defaultSubject: '',
      );
      todayReviews = enrichedReviews
          .map((e) => SupervisorReviewModel.fromJson(e))
          .toList();

      // 4. Fetch Weekly Report (get the latest evaluation for this student on or before the selected date)
      final weeklyRes = await _supabase
          .from('weekly_evaluations')
          .select()
          .eq('student_id', student!.id)
          .lte('created_at', endOfDayUtc)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (weeklyRes != null) {
        final enrichedWeekly = await _enrichRowsWithTeacherInfo(
          [weeklyRes],
          defaultSubject: 'أسبوعي',
        );
        weeklyReport = WeeklyReportModel.fromJson(enrichedWeekly.first);
      } else {
        weeklyReport = null;
      }
    } catch (e) {
      errorMessage = 'حدث خطأ أثناء تحديث التقارير: $e';
      debugPrint('StudentProvider error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch all weekly evaluations for a given week number + year
  Future<void> fetchWeeklyReports(int week, int year) async {
    if (student == null) return;

    selectedWeek = week;
    selectedYear = year;
    isLoadingWeekly = true;
    notifyListeners();

    try {
      final startOfYear = DateTime(year, 1, 1);
      final startOfWeek = startOfYear.add(Duration(days: (week - 1) * 7));
      final endOfWeek = startOfWeek.add(
          const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

      final startStr = startOfWeek.toIso8601String().split('T')[0];
      final endStr = endOfWeek.toIso8601String().split('T')[0];

      final res = await _supabase
          .from('weekly_evaluations')
          .select()
          .eq('student_id', student!.id)
          .gte('created_at', '${startStr}T00:00:00Z')
          .lte('created_at', '${endStr}T23:59:59Z')
          .order('created_at', ascending: false);

      final enrichedWeekly = await _enrichRowsWithTeacherInfo(
        res as List,
        defaultSubject: 'أسبوعي',
      );
      weeklyReports =
          enrichedWeekly.map((w) => WeeklyReportModel.fromJson(w)).toList();
    } catch (e) {
      debugPrint('fetchWeeklyReports error: $e');
      weeklyReports = [];
    } finally {
      isLoadingWeekly = false;
      notifyListeners();
    }
  }

  void changeDate(DateTime newDate) {
    fetchReportsForDate(newDate);
  }

  void changeWeek(int week, int year) {
    fetchWeeklyReports(week, year);
  }

  @override
  void dispose() {
    _dailyReportsChannel?.unsubscribe();
    _supervisorReviewsChannel?.unsubscribe();
    _weeklyEvaluationsChannel?.unsubscribe();
    super.dispose();
  }
}

