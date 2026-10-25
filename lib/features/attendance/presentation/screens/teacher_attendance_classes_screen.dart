import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/attendance/presentation/screens/mark_attendance_screen.dart';

class TeacherAttendanceClassesScreen extends StatefulWidget {
  const TeacherAttendanceClassesScreen({super.key});

  @override
  State<TeacherAttendanceClassesScreen> createState() =>
      _TeacherAttendanceClassesScreenState();
}

class _TeacherAttendanceClassesScreenState
    extends State<TeacherAttendanceClassesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
      final classProvider = Provider.of<MadrasaClassProvider>(context, listen: false);
      final teacherId = authProvider.appUser?.teacherId;
      
      if (teacherId != null && teacherId.isNotEmpty) {
        attendanceProvider.initForTeacher(teacherId);
        classProvider.fetchClasses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final teacherId = authProvider.appUser?.teacherId;
    
    if (teacherId == null || teacherId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.attendance)),
        body: Center(
          child: Text(l10n.teacherNotLinked),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendance),
      ),
      body: Consumer2<AttendanceProvider, MadrasaClassProvider>(
        builder: (context, attendanceProvider, classProvider, child) {
          if (attendanceProvider.isLoading || classProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (attendanceProvider.error != null) {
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

          final classIds = attendanceProvider.authorizedClassIds;
          debugPrint('=== DEBUG LOG: ATTENDANCE CLASS SCREEN ===');
          debugPrint('ATTENDANCE CLASS SCREEN: authorizedClassIds received: $classIds');
          debugPrint('ATTENDANCE CLASS SCREEN: available class IDs in MadrasaClassProvider: ${classProvider.classes.map((c) => c.id).toList()}');

          if (classIds.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  l10n.noClassesAssignedToYou,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: classIds.length,
            itemBuilder: (context, index) {
              final classId = classIds[index];
              debugPrint('ATTENDANCE CLASS SCREEN: resolving classId $classId');
              MadrasaClass madrasaClass;
              try {
                madrasaClass = classProvider.classes.firstWhere(
                  (c) => c.id == classId,
                );
                debugPrint('ATTENDANCE CLASS SCREEN: resolved $classId successfully');
              } catch (e, stackTrace) {
                debugPrint('ATTENDANCE CLASS SCREEN: resolving $classId FAILED: $e');
                debugPrintStack(stackTrace: stackTrace);
                throw Exception('Class not found');
              }

              final languageCode = Localizations.localeOf(context).languageCode;
              String localizedName;
              switch (languageCode) {
                case 'ur':
                  localizedName = madrasaClass.nameUr;
                  break;
                case 'ar':
                  localizedName = madrasaClass.nameAr;
                  break;
                default:
                  localizedName = madrasaClass.nameEn;
              }

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12.0),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  title: Text(
                    localizedName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MarkAttendanceScreen(
                          classId: classId,
                          className: localizedName,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
