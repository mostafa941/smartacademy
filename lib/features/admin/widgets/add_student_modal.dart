import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../providers/admin_provider.dart';
import 'age_group_selector_field.dart';

class AddStudentModal extends StatefulWidget {
  final AdminProvider provider;
  final String? initialAgeGroup;

  const AddStudentModal({
    super.key,
    required this.provider,
    this.initialAgeGroup,
  });

  @override
  State<AddStudentModal> createState() => _AddStudentModalState();
}

class _AddStudentModalState extends State<AddStudentModal> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final customAgeGroupCtrl = TextEditingController();

  late String selectedAgeGroup;
  bool _isCustomAgeGroup = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final available = widget.provider.ageGroups;
    if (widget.initialAgeGroup != null &&
        widget.initialAgeGroup!.trim().isNotEmpty &&
        available.contains(widget.initialAgeGroup!.trim())) {
      selectedAgeGroup = widget.initialAgeGroup!.trim();
    } else if (available.isNotEmpty) {
      selectedAgeGroup = available.first;
    } else {
      selectedAgeGroup = 'Baby Class';
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    customAgeGroupCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final String ageGroupToSave = _isCustomAgeGroup
        ? customAgeGroupCtrl.text.trim()
        : selectedAgeGroup;

    setState(() => _isLoading = true);
    final success = await widget.provider.addStudent(
      fullName: nameCtrl.text.trim(),
      parentPhone: phoneCtrl.text.trim(),
      ageGroup: ageGroupToSave,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم اضافة الطالب بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'حدث خطأ أثناء إضافة الطالب. يرجى التأكد من تطابق أعمدة قاعدة البيانات.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableGroups = widget.provider.ageGroups;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: 480,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: const Border(
              top: BorderSide(
                color: AppColors.modalBorder,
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
                    'إضافة طالب جديد',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.modalBorder,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'اسم الطالب:',
                      style: TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameCtrl,
                    textAlign: TextAlign.right,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'برجاء إدخال اسم الطالب'
                        : null,
                    decoration: outlineInputDecoration(),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'رقم هاتف ولي امر الطالب:',
                      style: TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: phoneCtrl,
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.phone,
                    decoration: outlineInputDecoration(),
                  ),
                  const SizedBox(height: 16),
                  AgeGroupSelectorField(
                    ageGroups: availableGroups,
                    selectedAgeGroup: selectedAgeGroup,
                    isCustomMode: _isCustomAgeGroup,
                    customController: customAgeGroupCtrl,
                    onExistingSelected: (val) {
                      setState(() {
                        selectedAgeGroup = val;
                        _isCustomAgeGroup = false;
                        customAgeGroupCtrl.clear();
                      });
                    },
                    onCustomModeSelected: () {
                      setState(() {
                        _isCustomAgeGroup = true;
                      });
                    },
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.addBtnBg,
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                                  'اضافة الطالب',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE6E6FA),
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(vertical: 12),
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

  InputDecoration outlineInputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
        borderSide: const BorderSide(color: AppColors.modalBorder),
      ),
    );
  }
}
