import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

ShimmerEffect _appShimmerEffect(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return ShimmerEffect(
    baseColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE9E4F5),
    highlightColor: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF7F5FC),
    duration: const Duration(milliseconds: 1300),
  );
}

Color _cardBg(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? const Color(0xFF1E1E1E) : Colors.white;
}

Color _innerSurfaceBg(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF6F4FB);
}

class SkeletonListLoading extends StatelessWidget {
  final int itemCount;
  const SkeletonListLoading({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.separated(
        itemCount: itemCount,
        padding: const EdgeInsets.symmetric(vertical: 8),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(radius: 22, child: Icon(Icons.person)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عنوان العنصر التجريبي',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text('تفاصيل فرعية قصيرة للعنصر'),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SkeletonCardLoading extends StatelessWidget {
  final int itemCount;
  const SkeletonCardLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: List.generate(
            itemCount,
            (index) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'العنوان الرئيسي',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'وصف للعنصر يمتد على عدة أسطر لإظهار حالة التحميل بشكل متناسق.',
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('التاريخ: 2026-01-01'),
                      Icon(Icons.more_vert),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton matching TeacherProfileTab and StudentProfileTab containers.
class SkeletonProfileLoading extends StatelessWidget {
  const SkeletonProfileLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);
    final innerColor = _innerSurfaceBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 56,
                  child: Icon(Icons.person, size: 48),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'اسم المعلم الكامل',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text('معلم المادة الدراسية - الفئات العمرية'),
              ),
              const SizedBox(height: 32),
              const Text('الاسم الكامل', style: TextStyle(fontSize: 15)),
              const SizedBox(height: 8),
              Container(
                height: 52,
                decoration: BoxDecoration(
                  color: innerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 20),
              const Text('الوصف الوظيفي', style: TextStyle(fontSize: 15)),
              const SizedBox(height: 8),
              Container(
                height: 92,
                decoration: BoxDecoration(
                  color: innerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: innerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton matching TeacherPublicProfileScreen (photo, name, subject, stages count, description).
class SkeletonTeacherPublicProfileLoading extends StatelessWidget {
  const SkeletonTeacherPublicProfileLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);
    final innerColor = _innerSurfaceBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  CircleAvatar(radius: 56, child: Icon(Icons.person, size: 48)),
                  SizedBox(height: 16),
                  Text(
                    'اسم المعلم بالكامل',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('معلم المادة الدراسية'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book_rounded, size: 28),
                      SizedBox(width: 12),
                      Text('المادة الدراسية', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                  Text('اسم المادة'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.groups_rounded, size: 28),
                          SizedBox(width: 12),
                          Text(
                            'عدد الفئات التي يدرسها',
                            style: TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                      Text('3 فئات'),
                    ],
                  ),
                  SizedBox(height: 14),
                  Row(
                    children: [
                      Text('KG1'),
                      SizedBox(width: 12),
                      Text('KG2'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.description_rounded, size: 28),
                      SizedBox(width: 12),
                      Text('نبذة عن المدرس', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 64,
                    decoration: BoxDecoration(
                      color: innerColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton matching StudentHomeTab (welcome card, date filter, attendance card, daily activity).
class SkeletonHomeLoading extends StatelessWidget {
  const SkeletonHomeLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);
    final innerColor = _innerSurfaceBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  CircleAvatar(radius: 28, child: Icon(Icons.person)),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلاً باسم الطالب',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text('الصف: KG1'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.calendar_month_rounded, size: 22),
                  Text('2026/12/7'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'حالة الحضور وتقييم اليوم',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      CircleAvatar(radius: 20, child: Icon(Icons.check)),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'حاضر',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text('حالة اليوم'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: innerColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(radius: 20, child: Icon(Icons.person)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('اسم المدرس'),
                              SizedBox(height: 4),
                              Text('المادة الدراسية'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'النشاط اليومي',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Icon(Icons.restaurant_rounded, size: 28),
                      SizedBox(height: 6),
                      Text('الوجبة'),
                      SizedBox(height: 4),
                      Text('حالة الوجبة'),
                    ],
                  ),
                  Column(
                    children: [
                      Icon(Icons.sports_esports_rounded, size: 28),
                      SizedBox(height: 6),
                      Text('الاستراحة'),
                      SizedBox(height: 4),
                      Text('حالة الاستراحة'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

/// Skeleton matching TeacherHomeTab horizontal student cards.
class SkeletonTeacherStudentsList extends StatelessWidget {
  final int itemCount;
  const SkeletonTeacherStudentsList({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.separated(
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(radius: 14, child: Icon(Icons.check, size: 14)),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'اسم الطالب الكامل',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text('الفئة: KG1', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                    SizedBox(width: 12),
                    CircleAvatar(radius: 22, child: Icon(Icons.person)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton matching CategoriesTab stage cards.
class SkeletonCategoriesList extends StatelessWidget {
  final int itemCount;
  const SkeletonCategoriesList({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'الفئات العمرية التي تدرسها',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(Icons.arrow_forward_ios, size: 16),
                        Row(
                          children: [
                            Text(
                              'الفئة العمرية',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 16),
                            CircleAvatar(
                              radius: 24,
                              child: Icon(Icons.people_alt),
                            ),
                          ],
                        ),
                      ],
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
}

/// Skeleton matching StudentAttendanceHistoryTab rows.
class SkeletonAttendanceHistoryList extends StatelessWidget {
  final int itemCount;
  const SkeletonAttendanceHistoryList({super.key, this.itemCount = 8});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 18, child: Icon(Icons.check)),
                    SizedBox(width: 12),
                    Text(
                      'حاضر',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text('2026-12-07', style: TextStyle(fontSize: 15)),
                    SizedBox(width: 8),
                    Icon(Icons.calendar_today_rounded, size: 18),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton matching StudentNotesTab daily & weekly evaluation cards.
class SkeletonStudentEvaluationsList extends StatelessWidget {
  final int itemCount;
  const SkeletonStudentEvaluationsList({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);
    final innerColor = _innerSurfaceBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'اسم المعلم',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text('المادة الدراسية', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                    SizedBox(width: 12),
                    CircleAvatar(radius: 22, child: Icon(Icons.person)),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('حاضر'),
                    Text(
                      'التقييم اليومي',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: innerColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton matching WeeklyReportsScreen cards in the Teacher app.
class SkeletonWeeklyReportsList extends StatelessWidget {
  final int itemCount;
  const SkeletonWeeklyReportsList({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardBg(context);
    final innerColor = _innerSurfaceBg(context);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('أكمل الواجبات'),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'اسم الطالب الكامل',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text('KG1', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        SizedBox(width: 10),
                        CircleAvatar(radius: 20, child: Icon(Icons.person)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: innerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Keep legacy grid class available if referenced anywhere.
class SkeletonStudentsGrid extends StatelessWidget {
  final int itemCount;
  const SkeletonStudentsGrid({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return SkeletonTeacherStudentsList(itemCount: itemCount);
  }
}

// Skeleton for Notifications
class SkeletonNotifications extends StatelessWidget {
  final int itemCount;
  const SkeletonNotifications({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = _cardBg(context);
    final iconBgColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE6E6FA);

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: itemCount,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_active_rounded, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عنوان الإشعار',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'محتوى الإشعار يظهر هنا مع تفاصيل إضافية عن الحدث',
                      ),
                      SizedBox(height: 8),
                      Text(
                        '2026-12-07 • 09:30 AM',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Skeleton for Teacher Daily Reports
class SkeletonDailyReports extends StatelessWidget {
  final int itemCount;
  const SkeletonDailyReports({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = _cardBg(context);
    final badgeColor =
        isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200;

    return Skeletonizer(
      enabled: true,
      effect: _appShimmerEffect(context),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: itemCount,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('حاضر'),
                    ),
                    const Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'اسم الطالب',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('الصف الدراسي', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        SizedBox(width: 10),
                        CircleAvatar(radius: 20, child: Icon(Icons.person)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Row(
                      children: [
                        Text('5', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(width: 4),
                        Icon(Icons.star_rounded, size: 18),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.check_circle, size: 18),
                        SizedBox(width: 4),
                        Text('استراحة'),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.check_circle, size: 18),
                        SizedBox(width: 4),
                        Text('وجبة'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
