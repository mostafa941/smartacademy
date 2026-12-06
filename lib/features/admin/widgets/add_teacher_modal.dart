import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_colors.dart';
import '../providers/admin_provider.dart';
import '../utils/phone_validator.dart';

class AddTeacherModal extends StatefulWidget {
  final AdminProvider provider;

  const AddTeacherModal({super.key, required this.provider});

  @override
  State<AddTeacherModal> createState() => _AddTeacherModalState();
}

class _AddTeacherModalState extends State<AddTeacherModal> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _customAgeGroupController = TextEditingController();

  String? _selectedSubject;
  final List<String> _subjects = [
    'English',
    'Math',
    'UcMath',
    'عربي',
    'حساب',
    'قرأن و سلوكيات و أداب',
  ];

  // قائمة الفئات المختارة
  final List<String> _selectedAgeGroups = [];
  late final List<String> _availableAgeGroups;
  bool _showCustomAgeGroupInput = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _availableAgeGroups = List<String>.from(widget.provider.ageGroups);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _customAgeGroupController.dispose();
    super.dispose();
  }

  void _addCustomAgeGroup() {
    final raw = _customAgeGroupController.text.trim();
    if (raw.isEmpty) return;

    final existingMatch = _availableAgeGroups.firstWhere(
      (g) => g.toLowerCase() == raw.toLowerCase(),
      orElse: () => '',
    );
    final stageName = existingMatch.isNotEmpty ? existingMatch : raw;

    setState(() {
      if (!_availableAgeGroups.contains(stageName)) {
        _availableAgeGroups.add(stageName);
      }
      if (!_selectedAgeGroups.contains(stageName)) {
        _selectedAgeGroups.add(stageName);
      }
      _customAgeGroupController.clear();
      _showCustomAgeGroupInput = false;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedAgeGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('برجاء اختيار فئة عمرية واحدة على الأقل'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final normalizedPhone = DigitsOnlyArabicAwareFormatter.normalizeDigits(
        _phoneController.text.trim(),
      );
      final success = await widget.provider.addTeacher(
        fullName: _nameController.text.trim(),
        phone: normalizedPhone,
        subject: _selectedSubject ?? '',
        ageGroups: _selectedAgeGroups,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة المدرس بنجاح')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'حدث خطأ أثناء إضافة المدرس. راجع التيرمينال للتفاصيل.',
            ),
          ),
        );
      }
    } on PostgrestException catch (e) {
      debugPrint('================ FULL SUPABASE ERROR ================');
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.message}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');
      debugPrint('=====================================================');

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ Supabase (${e.code}): ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      debugPrint('================ GENERAL ERROR ================');
      debugPrint(e.toString());
      debugPrint('===============================================');

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ عام: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 480,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: const Border(
              top: BorderSide(
                color: AppColors.sidebarBg,
                width: 8,
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'إضافة مدرس جديد',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.sidebarBg,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // اسم المدرس
                  _buildFieldLabel('اسم المدرس:'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textAlign: TextAlign.right,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'برجاء إدخال اسم المدرس'
                        : null,
                    decoration: _inputDecoration(''),
                  ),
                  const SizedBox(height: 16),

                  // رقم هاتف المدرس
                  _buildFieldLabel('رقم هاتف المدرس:'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.phone,
                    inputFormatters: const [DigitsOnlyArabicAwareFormatter()],
                    validator: validateTeacherPhone,
                    decoration: _inputDecoration('أدخل أي رقم هاتف (10 أرقام على الأقل)'),
                  ),
                  const SizedBox(height: 16),

                  // المادة الدراسية
                  _buildFieldLabel('المادة الدراسية:'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSubject,
                    alignment: AlignmentDirectional.centerEnd,
                    items: _subjects.map((subject) {
                      return DropdownMenuItem(
                        value: subject,
                        child: Text(
                          subject,
                          style: const TextStyle(
                            fontFamily: 'smart_font',
                            color: Color(0xFF2A1B38),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedSubject = val;
                      });
                    },
                    validator: (val) => val == null || val.isEmpty
                        ? 'برجاء اختيار المادة الدراسية'
                        : null,
                    decoration: _inputDecoration(''),
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: Color(0xFF724F96),
                    ),
                    dropdownColor: Colors.white,
                  ),
                  const SizedBox(height: 16),

                  // الفئات العمرية (اختيار متعدد)
                  _buildFieldLabel('الفئة العمرية (يمكنك اختيار أكثر من فئة):'),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._availableAgeGroups.map<Widget>((group) {
                          final isSelected = _selectedAgeGroups.contains(group);
                          return FilterChip(
                            label: Text(group),
                            selected: isSelected,
                            selectedColor:
                                AppColors.sidebarBg.withValues(alpha: 0.15),
                            checkmarkColor: AppColors.sidebarBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.sidebarBg
                                    : Colors.black26,
                              ),
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? AppColors.sidebarBg
                                  : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedAgeGroups.add(group);
                                } else {
                                  _selectedAgeGroups.remove(group);
                                }
                              });
                            },
                          );
                        }),
                        ActionChip(
                          avatar: const Icon(
                            Icons.add,
                            size: 16,
                            color: AppColors.sidebarBg,
                          ),
                          label: const Text(
                            'إضافة فئة',
                            style: TextStyle(
                              color: AppColors.sidebarBg,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: const Color(0xFFE6E6FA),
                          side: BorderSide.none,
                          onPressed: () {
                            setState(() {
                              _showCustomAgeGroupInput =
                                  !_showCustomAgeGroupInput;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  if (_showCustomAgeGroupInput) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customAgeGroupController,
                            textAlign: TextAlign.right,
                            onSubmitted: (_) => _addCustomAgeGroup(),
                            decoration: _inputDecoration('اكتب اسم الفئة الجديدة'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sidebarBg,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _addCustomAgeGroup,
                          child: const Text(
                            'إضافة',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 28),

                  // الأزرار
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE6E6FA),
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'إلغاء',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.addBtnBg,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _isLoading ? null : _submit,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'اضافة المدرس',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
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

  Widget _buildFieldLabel(String label) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Colors.black38),
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.sidebarBg),
      ),
    );
  }
}
