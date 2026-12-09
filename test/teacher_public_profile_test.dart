import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_academy/core/widgets/skeleton_loading.dart';
import 'package:smart_academy/features/student/models/daily_report_model.dart';
import 'package:smart_academy/features/student/models/student_model.dart';
import 'package:smart_academy/features/student/models/supervisor_review_model.dart';
import 'package:smart_academy/features/student/models/weekly_report_model.dart';
import 'package:smart_academy/features/student/providers/student_provider.dart';
import 'package:smart_academy/features/student/screens/student_home_tab.dart';
import 'package:smart_academy/features/student/screens/student_notes_tab.dart';
import 'package:smart_academy/features/student/screens/teacher_profile_view_screen.dart';
import 'package:smart_academy/features/student/widgets/teacher_avatar_widget.dart';

class FakeStudentProvider extends StudentProvider {
  FakeStudentProvider({
    StudentModel? initialStudent,
    List<DailyReportModel> initialDaily = const [],
    List<SupervisorReviewModel> initialReviews = const [],
    List<WeeklyReportModel> initialWeekly = const [],
  }) {
    student = initialStudent;
    dailyReports = initialDaily;
    dailyReport = initialDaily.isNotEmpty ? initialDaily.first : null;
    todayReviews = initialReviews;
    weeklyReports = initialWeekly;
    weeklyReport = initialWeekly.isNotEmpty ? initialWeekly.first : null;
  }

  @override
  Future<void> fetchReportsForDate(DateTime date) async {}

  @override
  Future<void> fetchWeeklyReports(int week, int year) async {}
}

void main() {
  group('Student report models teacherId parsing', () {
    test('parses teacher_id in DailyReportModel, WeeklyReportModel, and SupervisorReviewModel', () {
      final daily = DailyReportModel.fromJson({
        'id': 'd1',
        'student_id': 's1',
        'report_date': '2026-12-06',
        'teacher_id': 't-100',
        'teacher_name': 'أ. سارة',
      });
      final weekly = WeeklyReportModel.fromJson({
        'id': 'w1',
        'student_id': 's1',
        'created_at': '2026-12-06T10:00:00Z',
        'teacher_id': 't-200',
        'teacher_name': 'أ. منى',
      });
      final review = SupervisorReviewModel.fromJson({
        'id': 'r1',
        'student_id': 's1',
        'review_date': '2026-12-06',
        'teacher_id': 't-300',
        'teacher_name': 'أ. هدى',
        'subject': 'عربي',
        'notes': 'ممتاز',
        'behavior_rating': 'مميز',
      });

      expect(daily.teacherId, 't-100');
      expect(weekly.teacherId, 't-200');
      expect(review.teacherId, 't-300');
    });
  });

  group('TeacherPublicProfileScreen', () {
    testWidgets('displays teacher photo fallback, name, description, and stages count', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: TeacherPublicProfileScreen(
            teacherId: 't1',
            teacherName: 'أ. سارة محمود',
            loader: () async => const TeacherProfileDetails(
              name: 'أ. سارة محمود',
              description: 'معلمة لغة إنجليزية بخبرة ٧ سنوات في تعليم الأطفال.',
              stages: ['Baby Class', 'KG1', 'KG2'],
              subjects: ['English'],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ملف المدرس'), findsOneWidget);
      expect(find.text('أ. سارة محمود'), findsOneWidget);
      expect(find.text('معلم English'), findsOneWidget);
      expect(find.text('المادة الدراسية'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(
        find.text('معلمة لغة إنجليزية بخبرة ٧ سنوات في تعليم الأطفال.'),
        findsOneWidget,
      );
      expect(find.text('3 فئات'), findsOneWidget);
      expect(find.text('Baby Class'), findsOneWidget);
      expect(find.text('KG1'), findsOneWidget);
      expect(find.text('KG2'), findsOneWidget);
      expect(find.byType(TeacherAvatarWidget), findsOneWidget);
    });

    testWidgets('shows friendly fallbacks when description is empty and 0 stages', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: TeacherPublicProfileScreen(
            teacherId: 't2',
            teacherName: 'أ. كريم',
            loader: () async => const TeacherProfileDetails(
              name: 'أ. كريم',
              description: '',
              stages: [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أ. كريم'), findsOneWidget);
      expect(find.text('لم يضف المدرس وصفاً بعد'), findsOneWidget);
      expect(find.text('لا توجد فئات مسجلة'), findsOneWidget);
    });
  });

  group('StudentNotesTab teacher avatar navigation', () {
    testWidgets('tapping teacher avatar on daily card opens TeacherPublicProfileScreen', (tester) async {
      final provider = FakeStudentProvider(
        initialDaily: [
          DailyReportModel(
            id: 'd1',
            studentId: 's1',
            reportDate: DateTime.now(),
            isPresent: true,
            stars: 5,
            teacherId: 't1',
            teacherName: 'أ. ندى',
            subject: 'Math',
          ),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<StudentProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(
              body: StudentNotesTab(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final avatarFinder = find.byType(TeacherAvatarWidget);
      expect(avatarFinder, findsOneWidget);

      await tester.tap(avatarFinder);
      await tester.pumpAndSettle();

      expect(find.byType(TeacherPublicProfileScreen), findsOneWidget);
      expect(find.text('أ. ندى'), findsOneWidget);
    });

    testWidgets('tapping teacher avatar on weekly card opens TeacherPublicProfileScreen', (tester) async {
      final provider = FakeStudentProvider(
        initialWeekly: [
          WeeklyReportModel(
            id: 'w1',
            studentId: 's1',
            createdAt: DateTime.now(),
            completedDuties: true,
            completedLessons: 'الدرس الأول',
            note: 'أداء رائع',
            weekNumber: 49,
            year: 2026,
            teacherId: 't2',
            teacherName: 'أ. ريم',
            subject: 'عربي',
          ),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<StudentProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(
              body: StudentNotesTab(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to weekly tab
      await tester.tap(find.text('أسبوعية'));
      await tester.pumpAndSettle();

      final avatarFinder = find.byType(TeacherAvatarWidget);
      expect(avatarFinder, findsOneWidget);

      await tester.tap(avatarFinder);
      await tester.pumpAndSettle();

      expect(find.byType(TeacherPublicProfileScreen), findsOneWidget);
      expect(find.text('أ. ريم'), findsOneWidget);
    });

    testWidgets('tapping teacher avatar on review card opens TeacherPublicProfileScreen', (tester) async {
      final provider = FakeStudentProvider(
        initialReviews: [
          SupervisorReviewModel(
            id: 'r1',
            studentId: 's1',
            reviewDate: DateTime.now(),
            teacherId: 't3',
            teacherName: 'أ. نور',
            subject: 'حساب',
            notes: 'مشاركة متميزة',
            behaviorRating: 'مميز',
          ),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<StudentProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Scaffold(
              body: StudentNotesTab(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final avatarFinder = find.byType(TeacherAvatarWidget);
      expect(avatarFinder, findsOneWidget);

      await tester.tap(avatarFinder);
      await tester.pumpAndSettle();

      expect(find.byType(TeacherPublicProfileScreen), findsOneWidget);
      expect(find.text('أ. نور'), findsOneWidget);
    });
  });

  group('StudentHomeTab evaluating teacher visibility and navigation', () {
    testWidgets('shows evaluating teacher name, rating, note, and opens profile on tap', (tester) async {
      final provider = FakeStudentProvider(
        initialStudent: StudentModel(
          id: 's1',
          name: 'مصطفى جمال',
          grade: 'KG1',
          parentPhone: '01012345678',
        ),
        initialDaily: [
          DailyReportModel(
            id: 'd1',
            studentId: 's1',
            reportDate: DateTime.now(),
            isPresent: true,
            stars: 5,
            note: 'ممتاز اليوم',
            teacherId: 't1',
            teacherName: 'أ. هاجر محمد',
            subject: 'English',
          ),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<StudentProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: StudentHomeTab(
                  userId: 's1',
                  userName: 'مصطفى جمال',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أ. هاجر محمد'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('ممتاز اليوم'), findsOneWidget);

      await tester.tap(find.byType(TeacherAvatarWidget).first);
      await tester.pumpAndSettle();

      expect(find.byType(TeacherPublicProfileScreen), findsOneWidget);
      expect(find.text('أ. هاجر محمد'), findsOneWidget);
    });
  });

  group('Skeleton loading widgets layout', () {
    testWidgets('all custom skeleton loaders build cleanly without overflow', (tester) async {
      final widgets = <Widget>[
        const SkeletonHomeLoading(),
        const SkeletonProfileLoading(),
        const SkeletonTeacherPublicProfileLoading(),
        const SkeletonTeacherStudentsList(),
        const SkeletonCategoriesList(),
        const SkeletonAttendanceHistoryList(),
        const SkeletonStudentEvaluationsList(),
        const SkeletonWeeklyReportsList(),
        const SkeletonNotifications(),
        const SkeletonDailyReports(),
      ];

      for (final widget in widgets) {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(body: widget),
            ),
          ),
        );
        await tester.pump();
      }
    });
  });
}
