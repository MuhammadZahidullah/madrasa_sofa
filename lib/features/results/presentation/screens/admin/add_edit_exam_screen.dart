import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import '../../../domain/entities/exam.dart';
import '../../providers/exam_provider.dart';

class AddEditExamScreen extends StatefulWidget {
  final Exam? exam;

  const AddEditExamScreen({super.key, this.exam});

  @override
  State<AddEditExamScreen> createState() => _AddEditExamScreenState();
}

class _AddEditExamScreenState extends State<AddEditExamScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleEnController;
  late TextEditingController _titleUrController;
  late TextEditingController _titleArController;
  late TextEditingController _academicYearController;
  late TextEditingController _totalMarksController;
  late TextEditingController _passingMarksController;

  late String _examType;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _isActive;
  bool _isSaving = false;

  bool get isEditing => widget.exam != null;

  @override
  void initState() {
    super.initState();
    final exam = widget.exam;
    _titleEnController = TextEditingController(text: exam?.titleEn ?? '');
    _titleUrController = TextEditingController(text: exam?.titleUr ?? '');
    _titleArController = TextEditingController(text: exam?.titleAr ?? '');
    _academicYearController = TextEditingController(
      text: exam?.academicYear ?? '${DateTime.now().year}-${DateTime.now().year + 1}',
    );
    _totalMarksController = TextEditingController(
      text: exam != null ? exam.totalMarks.toStringAsFixed(0) : '100',
    );
    _passingMarksController = TextEditingController(
      text: exam != null ? exam.passingMarks.toStringAsFixed(0) : '40',
    );

    _examType = exam?.examType ?? 'Term';
    _startDate = exam?.startDate ?? DateTime.now();
    _endDate = exam?.endDate ?? DateTime.now().add(const Duration(days: 7));
    _isActive = exam?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleEnController.dispose();
    _titleUrController.dispose();
    _titleArController.dispose();
    _academicYearController.dispose();
    _totalMarksController.dispose();
    _passingMarksController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isAfter(_startDate) ? _endDate : _startDate,
      firstDate: _startDate,
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _saveExam() async {
    if (!_formKey.currentState!.validate()) return;

    final totalMarks = double.tryParse(_totalMarksController.text.trim()) ?? 100.0;
    final passingMarks = double.tryParse(_passingMarksController.text.trim()) ?? (totalMarks * 0.40);

    if (totalMarks <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Total marks must be greater than zero')),
      );
      return;
    }

    if (passingMarks > totalMarks || passingMarks < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passing marks must be between 0 and total marks')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final provider = Provider.of<ExamProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;

    final examToSave = Exam(
      id: widget.exam?.id ?? '',
      nameEn: _titleEnController.text.trim(),
      nameUr: _titleUrController.text.trim(),
      nameAr: _titleArController.text.trim(),
      examType: _examType,
      academicYear: _academicYearController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      totalMarks: totalMarks,
      passingMarks: passingMarks,
      isActive: _isActive,
      createdAt: widget.exam?.createdAt ?? DateTime.now(),
    );

    bool success;
    if (isEditing) {
      success = await provider.updateExam(examToSave);
    } else {
      success = await provider.addExam(examToSave);
    }

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? l10n.examUpdatedSuccess : l10n.examAddedSuccess,
            ),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Failed to save exam')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editExam : l10n.createExam),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.examTitleEn,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleEnController,
                        decoration: InputDecoration(
                          hintText: l10n.enterExamTitleEn,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if ((value == null || value.trim().isEmpty) &&
                              _titleUrController.text.trim().isEmpty &&
                              _titleArController.text.trim().isEmpty) {
                            return 'Please enter at least one exam title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.examTitleUr,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleUrController,
                        textDirection: TextDirection.rtl,
                        decoration: InputDecoration(
                          hintText: l10n.enterExamTitleUr,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.examTitleAr,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleArController,
                        textDirection: TextDirection.rtl,
                        decoration: InputDecoration(
                          hintText: l10n.enterExamTitleAr,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _examType,
                        decoration: InputDecoration(
                          labelText: l10n.examType,
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'Term',
                            child: Text(l10n.termExam),
                          ),
                          DropdownMenuItem(
                            value: 'Monthly',
                            child: Text(l10n.monthlyExam),
                          ),
                          DropdownMenuItem(
                            value: 'Final',
                            child: Text(l10n.finalExam),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _examType = val);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _academicYearController,
                        decoration: InputDecoration(
                          labelText: l10n.academicYear,
                          hintText: l10n.enterAcademicYear,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter academic year';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _selectStartDate,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: l10n.startDate,
                                  border: const OutlineInputBorder(),
                                  suffixIcon: const Icon(Icons.calendar_month),
                                ),
                                child: Text(dateFormat.format(_startDate)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: _selectEndDate,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: l10n.endDate,
                                  border: const OutlineInputBorder(),
                                  suffixIcon: const Icon(Icons.calendar_month),
                                ),
                                child: Text(dateFormat.format(_endDate)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _totalMarksController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.totalMarks,
                                border: const OutlineInputBorder(),
                              ),
                              validator: (val) {
                                final d = double.tryParse(val ?? '');
                                if (d == null || d <= 0) {
                                  return 'Must be > 0';
                                }
                                return null;
                              },
                              onChanged: (val) {
                                final total = double.tryParse(val) ?? 100.0;
                                if (!isEditing || _passingMarksController.text.isEmpty) {
                                  _passingMarksController.text = (total * 0.40).toStringAsFixed(0);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _passingMarksController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.passingMarks,
                                border: const OutlineInputBorder(),
                              ),
                              validator: (val) {
                                final d = double.tryParse(val ?? '');
                                if (d == null || d < 0) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.activeStatus),
                        subtitle: Text(
                          _isActive ? l10n.active : l10n.inactive,
                        ),
                        value: _isActive,
                        activeThumbColor: AppTheme.primaryColor,
                        onChanged: (val) => setState(() => _isActive = val),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveExam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEditing ? l10n.editExam : l10n.createExam,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
