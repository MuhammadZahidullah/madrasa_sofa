import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final String classId;
  final String className;

  const MarkAttendanceScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
      attendanceProvider.selectClass(widget.classId);
    });
  }

  Future<void> _saveAttendance(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    
    final teacherId = authProvider.appUser?.teacherId;
    if (teacherId == null || teacherId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.teacherNotLinked)),
      );
      return;
    }

    // Check if any student is marked
    final hasMarkedStudents = attendanceProvider.attendanceState.values.any((status) => status != null);
    if (!hasMarkedStudents) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.markAtLeastOneStudent)),
      );
      return;
    }

    final success = await attendanceProvider.saveAttendance(teacherId);
    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.attendanceSavedSuccess),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(attendanceProvider.error ?? l10n.fieldRequired), // Provide generic fallback
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.attendance} - ${widget.className}'),
      ),
      body: Consumer<AttendanceProvider>(
        builder: (context, attendanceProvider, child) {
          if (attendanceProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (attendanceProvider.error != null && !attendanceProvider.hasLoaded) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  attendanceProvider.error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final students = attendanceProvider.students;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Theme.of(context).primaryColor.withAlpha(25), // ~0.1 opacity (25.5)
                width: double.infinity,
                child: Text(
                  l10n.attendanceDate(attendanceProvider.currentDateKey),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: students.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noStudentsFound,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8.0),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          final status = attendanceProvider.attendanceState[student.id];

                          return _StudentAttendanceCard(
                            student: student,
                            status: status,
                            onStatusChanged: (newStatus) {
                              attendanceProvider.setStudentStatus(student.id, newStatus);
                            },
                            l10n: l10n,
                          );
                        },
                      ),
              ),
              if (students.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(12), // ~0.05 opacity (12.75)
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: attendanceProvider.isSaving
                          ? null
                          : () => _saveAttendance(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: attendanceProvider.isSaving
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l10n.saveAttendance,
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StudentAttendanceCard extends StatelessWidget {
  final Student student;
  final AttendanceStatus? status;
  final ValueChanged<AttendanceStatus> onStatusChanged;
  final AppLocalizations l10n;

  const _StudentAttendanceCard({
    required this.student,
    required this.status,
    required this.onStatusChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Determine card styling based on whether it is marked or unmarked
    final isUnmarked = status == null;
    
    return Card(
      elevation: isUnmarked ? 1 : 2,
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: isUnmarked 
            ? BorderSide(color: Colors.orange.withAlpha(127), width: 1.5) // ~0.5 opacity
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    student.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (student.rollNumber.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withAlpha(25), // ~0.1 opacity
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${l10n.rollNumberPrefix} ${student.rollNumber}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatusButton(
                    label: l10n.present,
                    color: Colors.green,
                    isSelected: status == AttendanceStatus.present,
                    onTap: () => onStatusChanged(AttendanceStatus.present),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    label: l10n.absent,
                    color: Colors.red,
                    isSelected: status == AttendanceStatus.absent,
                    onTap: () => onStatusChanged(AttendanceStatus.absent),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    label: l10n.leave,
                    color: Colors.blue,
                    isSelected: status == AttendanceStatus.leave,
                    onTap: () => onStatusChanged(AttendanceStatus.leave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : Colors.grey.withAlpha(127), // ~0.5 opacity
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade700,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
