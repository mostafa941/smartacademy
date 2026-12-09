import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/daily_report_model.dart';
import '../providers/student_provider.dart';
import '../widgets/date_filter_widget.dart';
import '../widgets/teacher_avatar_widget.dart';
import 'teacher_profile_view_screen.dart';

class StudentHomeTab extends StatelessWidget {
  final String userId;
  final String userName;

  const StudentHomeTab({
    super.key,
    required this.userId,
    required this.userName,
  });

  void _openTeacherProfile(
    BuildContext context, {
    String? teacherId,
    String? teacherName,
    String? teacherPhotoUrl,
    String? subject,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeacherPublicProfileScreen(
          teacherId: teacherId,
          teacherName: teacherName,
          teacherPhotoUrl: teacherPhotoUrl,
          subject: subject,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF2A1B38);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final provider = context.watch<StudentProvider>();

    final studentName = (provider.student?.name != null &&
            provider.student!.name.trim().isNotEmpty)
        ? provider.student!.name
        : (userName.trim().isNotEmpty ? userName : 'طالب');

    final studentGrade = (provider.student?.grade != null &&
            provider.student!.grade.trim().isNotEmpty)
        ? provider.student!.grade
        : 'غير محدد';

    final initial = studentName.isNotEmpty ? studentName[0] : '?';

    return RefreshIndicator(
      color: const Color(0xFF724F96),
      onRefresh: () => provider.fetchStudentData(userId, isParentPhone: false),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            // ── Welcome Card ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isDark
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: isDark
                        ? const Color(0xFF2A2A2A)
                        : const Color(0xFFEEEEEE),
                    backgroundImage: provider.student?.photoUrl != null &&
                            provider.student!.photoUrl!.isNotEmpty
                        ? CachedNetworkImageProvider(
                            provider.student!.photoUrl!,
                          )
                        : null,
                    child: provider.student?.photoUrl == null ||
                            provider.student!.photoUrl!.isEmpty
                        ? Text(
                            initial,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلاً $studentName 👋',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الصف: $studentGrade',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Date Filter ──
            const DateFilterWidget(),

            const SizedBox(height: 16),

            // ── Attendance Card ──
            _buildSectionTitle('حالة الحضور وتقييم اليوم', textColor),
            const SizedBox(height: 10),
            _buildAttendanceCard(
              context,
              provider,
              cardColor,
              textColor,
              isDark,
            ),

            const SizedBox(height: 20),

            // ── Daily Activity Card ──
            _buildSectionTitle('النشاط اليومي', textColor),
            const SizedBox(height: 10),
            _buildDailyActivityCard(provider, cardColor, textColor, isDark),

            const SizedBox(height: 20),

            // ── Weekly Report Section ──
            if (provider.weeklyReport != null) ...[
              _buildSectionTitle('التقرير الأسبوعي', textColor),
              const SizedBox(height: 10),
              _buildWeeklyCard(context, provider, cardColor, textColor, isDark),
              const SizedBox(height: 20),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      textAlign: TextAlign.right,
      style: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildAttendanceCard(
    BuildContext context,
    StudentProvider provider,
    Color cardColor,
    Color textColor,
    bool isDark,
  ) {
    final reports = provider.dailyReports;
    final report = provider.dailyReport;
    final bool isPresent = report?.isPresent ?? false;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: report == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'لا يوجد تقرير لهذا اليوم',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isPresent ? Colors.green : Colors.red,
                          ),
                          child: Icon(
                            isPresent ? Icons.check : Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isPresent ? 'حاضر' : 'غائب',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'حالة اليوم',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (isPresent && report.arrivalTime != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            report.arrivalTime!,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'وقت الحضور',
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                  ],
                ),
                if (reports.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Divider(color: Colors.grey.withValues(alpha: 0.2)),
                  const SizedBox(height: 10),
                  ...reports.map(
                    (item) => _buildEvaluatingTeacherRow(
                      context,
                      item,
                      textColor: textColor,
                      isDark: isDark,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildEvaluatingTeacherRow(
    BuildContext context,
    DailyReportModel report, {
    required Color textColor,
    required bool isDark,
  }) {
    final teacherName = (report.teacherName ?? '').trim().isNotEmpty
        ? report.teacherName!.trim()
        : 'المدرس';
    final subject = (report.subject ?? '').trim();
    final note = (report.note ?? '').trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262626) : const Color(0xFFF8F5FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TeacherAvatarWidget(
                name: teacherName,
                photoUrl: report.teacherPhotoUrl,
                size: 40,
                onTap: () => _openTeacherProfile(
                  context,
                  teacherId: report.teacherId,
                  teacherName: teacherName,
                  teacherPhotoUrl: report.teacherPhotoUrl,
                  subject: subject,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openTeacherProfile(
                    context,
                    teacherId: report.teacherId,
                    teacherName: teacherName,
                    teacherPhotoUrl: report.teacherPhotoUrl,
                    subject: subject,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacherName,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (subject.isNotEmpty)
                        Text(
                          subject,
                          style: const TextStyle(
                            color: Color(0xFF724F96),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: report.isPresent
                      ? Colors.green.withValues(alpha: 0.12)
                      : Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  report.isPresent ? 'حاضر' : 'غائب',
                  style: TextStyle(
                    color: report.isPresent ? Colors.green : Colors.red,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (report.stars > 0 || note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (report.stars > 0) ...[
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFCC00),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${report.stars}/5',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (note.isNotEmpty) const SizedBox(width: 10),
                ],
                if (note.isNotEmpty)
                  Expanded(
                    child: Text(
                      note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyActivityCard(
    StudentProvider provider,
    Color cardColor,
    Color textColor,
    bool isDark,
  ) {
    final report = provider.dailyReport;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: report == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'لا يوجد نشاط مسجل',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActivityItem(
                  icon: Icons.restaurant_rounded,
                  label: 'الوجبة',
                  value: report.mealEaten ? 'أكل ✅' : 'لم يأكل',
                  isGood: report.mealEaten,
                  textColor: textColor,
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.withValues(alpha: 0.3),
                ),
                _buildActivityItem(
                  icon: Icons.sports_esports_rounded,
                  label: 'الاستراحة',
                  value: report.breakTaken ? 'أخذ استراحة ✅' : 'لم يأخذ',
                  isGood: report.breakTaken,
                  textColor: textColor,
                ),
              ],
            ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isGood,
    required Color textColor,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: isGood ? const Color(0xFF724F96) : Colors.grey,
          size: 28,
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyCard(
    BuildContext context,
    StudentProvider provider,
    Color cardColor,
    Color textColor,
    bool isDark,
  ) {
    final weekly = provider.weeklyReport!;
    final teacherName = (weekly.teacherName ?? '').trim().isNotEmpty
        ? weekly.teacherName!.trim()
        : 'المدرس';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              TeacherAvatarWidget(
                name: teacherName,
                photoUrl: weekly.teacherPhotoUrl,
                size: 38,
                onTap: () => _openTeacherProfile(
                  context,
                  teacherId: weekly.teacherId,
                  teacherName: teacherName,
                  teacherPhotoUrl: weekly.teacherPhotoUrl,
                  subject: weekly.subject,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openTeacherProfile(
                    context,
                    teacherId: weekly.teacherId,
                    teacherName: teacherName,
                    teacherPhotoUrl: weekly.teacherPhotoUrl,
                    subject: weekly.subject,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacherName,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (weekly.subject != null &&
                          weekly.subject!.trim().isNotEmpty)
                        Text(
                          weekly.subject!,
                          style: const TextStyle(
                            color: Color(0xFF724F96),
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Icon(
                weekly.completedDuties
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: weekly.completedDuties ? Colors.green : Colors.red,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.menu_book_rounded, color: Color(0xFF724F96)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الدروس المنجزة:',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weekly.completedLessons,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.note_alt_rounded, color: Color(0xFF724F96)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ملاحظات المدرس:',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weekly.note,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
