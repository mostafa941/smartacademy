import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../providers/admin_provider.dart';
import 'age_group_selector_field.dart';

class EditStudentModal extends StatefulWidget {
  final AdminProvider provider;
  final Map<String, dynamic> student;

  const EditStudentModal({
    super.key,
    required this.provider,
    required this.student,
  });

  @override
  State<EditStudentModal> createState() => _EditStudentModalState();
}

class _EditStudentModalState extends State<EditStudentModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  final _customAgeGroupController = TextEditingController();

  late String _selectedAgeGroup;
  late List<String> _ageGroups;
  bool _isCustomAgeGroup = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.student['full_name'] ?? '');
    _phoneController =
        TextEditingController(text: widget.student['parent_phone'] ?? '');

    _ageGroups = List<String>.from(widget.provider.ageGroups);
    final current = (widget.student['age_group'] ?? '').toString().trim();
    final fallback = _ageGroups.isNotEmpty ? _ageGroups.first : 'Baby Class';
    if (current.isNotEmpty && current != 'غير محدد') {
      final resolved = widget.provider.resolveAgeGroupName(current);
      if (_ageGroups.contains(resolved)) {
        _selectedAgeGroup = resolved;
      } else {
        _selectedAgeGroup = fallback;
        _isCustomAgeGroup = true;
        _customAgeGroupController.text = resolved;
      }
    } else {
      _selectedAgeGroup = fallback;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _customAgeGroupController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final String ageGroupToSave = _isCustomAgeGroup
        ? _customAgeGroupController.text.trim()
        : _selectedAgeGroup;

    setState(() => _isLoading = true);
    final success = await widget.provider.updateStudent(
      id: widget.student['id'],
      fullName: _nameController.text.trim(),
      parentPhone: _phoneController.text.trim(),
      ageGroup: ageGroupToSave,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'تم التعديل بنجاح' : 'حدث خطأ أثناء التعديل'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('تعديل بيانات الطالب', textAlign: TextAlign.right),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textAlign: TextAlign.right,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'برجاء إدخال اسم الطالب'
                        : null,
                    decoration: const InputDecoration(labelText: 'اسم الطالب'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'رقم ولي الأمر'),
                  ),
                  const SizedBox(height: 16),
                  AgeGroupSelectorField(
                    ageGroups: _ageGroups,
                    selectedAgeGroup: _selectedAgeGroup,
                    isCustomMode: _isCustomAgeGroup,
                    customController: _customAgeGroupController,
                    accentColor: AppColors.sidebarBg,
                    label: 'المرحلة / الفئة العمرية:',
                    onExistingSelected: (val) {
                      setState(() {
                        _selectedAgeGroup = val;
                        _isCustomAgeGroup = false;
                        _customAgeGroupController.clear();
                      });
                    },
                    onCustomModeSelected: () {
                      setState(() {
                        _isCustomAgeGroup = true;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.sidebarBg),
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'حفظ التعديلات',
                    style: TextStyle(color: Colors.white),
                  ),
          ),
        ],
      ),
    );
  }
}
