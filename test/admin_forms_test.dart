import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_academy/features/admin/providers/admin_provider.dart';
import 'package:smart_academy/features/admin/utils/phone_validator.dart';
import 'package:smart_academy/features/admin/widgets/add_student_modal.dart';
import 'package:smart_academy/features/admin/widgets/add_teacher_modal.dart';
import 'package:smart_academy/features/admin/widgets/edit_student_modal.dart';
import 'package:smart_academy/features/admin/widgets/edit_teacher_modal.dart';

class FakeAdminProvider extends AdminProvider {
  FakeAdminProvider({List<String>? initialAgeGroups}) {
    if (initialAgeGroups != null) {
      for (final g in initialAgeGroups) {
        _extraAgeGroups.add(g);
      }
    }
  }

  final List<String> _extraAgeGroups = [];

  @override
  List<String> get ageGroups {
    final combined = List<String>.from(super.ageGroups);
    for (final g in _extraAgeGroups) {
      if (!combined.any((e) => e.toLowerCase() == g.toLowerCase())) {
        combined.add(g);
      }
    }
    return List.unmodifiable(combined);
  }

  String? lastStudentName;
  String? lastStudentPhone;
  String? lastStudentAgeGroup;

  dynamic lastUpdatedStudentId;
  String? lastUpdatedStudentName;
  String? lastUpdatedStudentPhone;
  String? lastUpdatedStudentAgeGroup;

  String? lastTeacherName;
  String? lastTeacherPhone;
  String? lastTeacherSubject;
  List<String>? lastTeacherAgeGroups;

  String? lastUpdatedTeacherId;
  String? lastUpdatedTeacherName;
  String? lastUpdatedTeacherPhone;
  String? lastUpdatedTeacherSubject;
  List<String>? lastUpdatedTeacherAgeGroups;

  @override
  Future<bool> addStudent({
    required String fullName,
    required String parentPhone,
    required String ageGroup,
  }) async {
    lastStudentName = fullName;
    lastStudentPhone = parentPhone;
    final resolved = resolveAgeGroupName(ageGroup);
    lastStudentAgeGroup = resolved;
    if (resolved.isNotEmpty &&
        !ageGroups.any((e) => e.toLowerCase() == resolved.toLowerCase())) {
      _extraAgeGroups.add(resolved);
    }
    notifyListeners();
    return true;
  }

  @override
  Future<bool> updateStudent({
    required dynamic id,
    required String fullName,
    required String parentPhone,
    required String ageGroup,
  }) async {
    lastUpdatedStudentId = id;
    lastUpdatedStudentName = fullName;
    lastUpdatedStudentPhone = parentPhone;
    final resolved = resolveAgeGroupName(ageGroup);
    lastUpdatedStudentAgeGroup = resolved;
    if (resolved.isNotEmpty &&
        !ageGroups.any((e) => e.toLowerCase() == resolved.toLowerCase())) {
      _extraAgeGroups.add(resolved);
    }
    notifyListeners();
    return true;
  }

  @override
  Future<bool> addTeacher({
    required String fullName,
    required String phone,
    required String subject,
    required List<String> ageGroups,
  }) async {
    lastTeacherName = fullName;
    lastTeacherPhone = phone;
    lastTeacherSubject = subject;
    lastTeacherAgeGroups = List<String>.from(ageGroups);
    for (final g in ageGroups) {
      final resolved = resolveAgeGroupName(g);
      if (resolved.isNotEmpty &&
          !this.ageGroups.any((e) => e.toLowerCase() == resolved.toLowerCase())) {
        _extraAgeGroups.add(resolved);
      }
    }
    notifyListeners();
    return true;
  }

  @override
  Future<bool> updateTeacher({
    required String teacherId,
    required String fullName,
    required String phone,
    required String subject,
    required List<String> ageGroups,
  }) async {
    lastUpdatedTeacherId = teacherId;
    lastUpdatedTeacherName = fullName;
    lastUpdatedTeacherPhone = phone;
    lastUpdatedTeacherSubject = subject;
    lastUpdatedTeacherAgeGroups = List<String>.from(ageGroups);
    notifyListeners();
    return true;
  }
}

Widget _wrapModal(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(child: child),
      ),
    ),
  );
}

void main() {
  group('Phone validation and digit formatting', () {
    test('rejects empty and under-10-digit phone numbers', () {
      expect(validateTeacherPhone(null), 'برجاء إدخال رقم الهاتف');
      expect(validateTeacherPhone('   '), 'برجاء إدخال رقم الهاتف');
      expect(
        validateTeacherPhone('123456789'),
        'رقم الهاتف يجب أن يكون 10 أرقام على الأقل',
      );
      expect(
        validateTeacherPhone('01012345'),
        'رقم الهاتف يجب أن يكون 10 أرقام على الأقل',
      );
      expect(
        validateTeacherPhone('010-1234-567'),
        'رقم الهاتف يجب أن يحتوي على أرقام فقط',
      );
    });

    test('accepts any phone number with 10 or more digits', () {
      expect(validateTeacherPhone('1234567890'), isNull);
      expect(validateTeacherPhone('0501234567'), isNull);
      expect(validateTeacherPhone('01012345678'), isNull);
      expect(validateTeacherPhone('966501234567'), isNull);
      expect(validateTeacherPhone('00201012345678'), isNull);
      expect(validateTeacherPhone('٠٥٠١٢٣٤٥٦٧'), isNull);
    });

    test('formatter converts Arabic numerals and strips non-digits', () {
      const formatter = DigitsOnlyArabicAwareFormatter();
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '+٢٠ 101-٢٣٤-5678',
          selection: TextSelection.collapsed(offset: 16),
        ),
      );
      expect(result.text, '201012345678');
      expect(result.selection.baseOffset, 12);
    });
  });

  group('AdminProvider age group resolution', () {
    test('exposes defaults and resolves case-insensitively or preserves custom', () {
      final provider = FakeAdminProvider();
      expect(provider.ageGroups, ['Baby Class', 'KG1', 'KG2']);
      expect(provider.resolveAgeGroupName('  kg1 '), 'KG1');
      expect(provider.resolveAgeGroupName('  KG3 '), 'KG3');
    });
  });

  group('AddStudentModal', () {
    testWidgets('selects existing age group from dropdown', (tester) async {
      final provider = FakeAdminProvider();
      await tester.pumpWidget(_wrapModal(AddStudentModal(provider: provider)));

      await tester.enterText(find.byType(TextFormField).at(0), 'سيف محمد');
      await tester.enterText(find.byType(TextFormField).at(1), '01012345678');

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('KG2').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('اضافة الطالب'));
      await tester.pumpAndSettle();

      expect(provider.lastStudentName, 'سيف محمد');
      expect(provider.lastStudentPhone, '01012345678');
      expect(provider.lastStudentAgeGroup, 'KG2');
    });

    testWidgets('adds custom age group manually when not present', (tester) async {
      final provider = FakeAdminProvider();
      await tester.pumpWidget(_wrapModal(AddStudentModal(provider: provider)));

      await tester.enterText(find.byType(TextFormField).at(0), 'ليان أحمد');
      await tester.enterText(find.byType(TextFormField).at(1), '01122334455');

      // Switch to custom age group mode via the dropdown option
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة فئة عمرية جديدة...').last);
      await tester.pumpAndSettle();

      // Empty custom age group fails validation
      await tester.tap(find.text('اضافة الطالب'));
      await tester.pumpAndSettle();
      expect(find.text('برجاء إدخال الفئة العمرية الجديدة'), findsOneWidget);
      expect(provider.lastStudentName, isNull);

      // Enter custom age group and submit
      await tester.enterText(find.byType(TextFormField).at(2), 'KG3');
      await tester.tap(find.text('اضافة الطالب'));
      await tester.pumpAndSettle();

      expect(provider.lastStudentName, 'ليان أحمد');
      expect(provider.lastStudentAgeGroup, 'KG3');
      expect(provider.ageGroups, contains('KG3'));
    });
  });

  group('EditStudentModal', () {
    testWidgets('preserves custom age group and allows adding another custom one', (tester) async {
      final provider = FakeAdminProvider(initialAgeGroups: ['KG3']);
      await tester.pumpWidget(
        _wrapModal(
          EditStudentModal(
            provider: provider,
            student: {
              'id': 's1',
              'full_name': 'عمر علي',
              'parent_phone': '01000000000',
              'age_group': 'KG3',
            },
          ),
        ),
      );

      expect(find.text('KG3'), findsOneWidget);

      await tester.tap(find.text('إضافة فئة جديدة'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(2), 'تمهيدي');
      await tester.tap(find.text('حفظ التعديلات'));
      await tester.pumpAndSettle();

      expect(provider.lastUpdatedStudentAgeGroup, 'تمهيدي');
      expect(provider.ageGroups, contains('تمهيدي'));
    });
  });

  group('AddTeacherModal & EditTeacherModal phone validation', () {
    testWidgets('AddTeacherModal rejects < 10 digits and accepts any 10+ digits', (tester) async {
      final provider = FakeAdminProvider(initialAgeGroups: ['KG3']);
      await tester.pumpWidget(_wrapModal(AddTeacherModal(provider: provider)));

      // Name & short 9-digit phone
      await tester.enterText(find.byType(TextFormField).at(0), 'أ. هدى');
      await tester.enterText(find.byType(TextFormField).at(1), '010123456');

      // Select subject
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Math').last);
      await tester.pumpAndSettle();

      // Select custom age group chip KG3 from provider
      await tester.ensureVisible(find.text('KG3'));
      await tester.tap(find.text('KG3'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('اضافة المدرس'));
      await tester.tap(find.text('اضافة المدرس'));
      await tester.pumpAndSettle();

      expect(
        find.text('رقم الهاتف يجب أن يكون 10 أرقام على الأقل'),
        findsOneWidget,
      );
      expect(provider.lastTeacherPhone, isNull);

      // Now enter any 10-digit non-010 phone (with Arabic digits too)
      await tester.ensureVisible(find.byType(TextFormField).at(1));
      await tester.enterText(find.byType(TextFormField).at(1), '٠٥٠١٢٣٤٥٦٧');
      await tester.ensureVisible(find.text('اضافة المدرس'));
      await tester.tap(find.text('اضافة المدرس'));
      await tester.pumpAndSettle();

      expect(provider.lastTeacherName, 'أ. هدى');
      expect(provider.lastTeacherPhone, '0501234567');
      expect(provider.lastTeacherSubject, 'Math');
      expect(provider.lastTeacherAgeGroups, ['KG3']);
    });

    testWidgets('AddTeacherModal allows adding custom stage and any >= 10 digit phone', (tester) async {
      final provider = FakeAdminProvider();
      await tester.pumpWidget(_wrapModal(AddTeacherModal(provider: provider)));

      await tester.enterText(find.byType(TextFormField).at(0), 'أ. كريم');
      await tester.enterText(find.byType(TextFormField).at(1), '+1-800-555-0199');

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('إضافة فئة'));
      await tester.tap(find.text('إضافة فئة'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('إضافة'));
      await tester.enterText(find.byType(TextField).last, 'Pre-KG');
      await tester.tap(find.text('إضافة'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('اضافة المدرس'));
      await tester.tap(find.text('اضافة المدرس'));
      await tester.pumpAndSettle();

      expect(provider.lastTeacherPhone, '18005550199');
      expect(provider.lastTeacherAgeGroups, ['Pre-KG']);
      expect(provider.ageGroups, contains('Pre-KG'));
    });

    testWidgets('EditTeacherModal validates min 10 digits and lists custom stages', (tester) async {
      final provider = FakeAdminProvider(initialAgeGroups: ['KG3']);
      await tester.pumpWidget(
        _wrapModal(
          EditTeacherModal(
            provider: provider,
            teacher: {
              'id': 't1',
              'full_name': 'أ. منى',
              'phone': '01012345678',
              'subject': 'English',
              'age_group': 'KG3',
            },
          ),
        ),
      );

      expect(find.text('KG3'), findsOneWidget);

      await tester.ensureVisible(find.byType(TextFormField).at(1));
      await tester.enterText(find.byType(TextFormField).at(1), '12345');
      await tester.ensureVisible(find.text('حفظ التعديلات'));
      await tester.tap(find.text('حفظ التعديلات'));
      await tester.pumpAndSettle();

      expect(
        find.text('رقم الهاتف يجب أن يكون 10 أرقام على الأقل'),
        findsOneWidget,
      );
      expect(provider.lastUpdatedTeacherPhone, isNull);

      await tester.ensureVisible(find.byType(TextFormField).at(1));
      await tester.enterText(find.byType(TextFormField).at(1), '966501234567');
      await tester.ensureVisible(find.text('حفظ التعديلات'));
      await tester.tap(find.text('حفظ التعديلات'));
      await tester.pumpAndSettle();

      expect(provider.lastUpdatedTeacherPhone, '966501234567');
      expect(provider.lastUpdatedTeacherAgeGroups, ['KG3']);
    });
  });
}
