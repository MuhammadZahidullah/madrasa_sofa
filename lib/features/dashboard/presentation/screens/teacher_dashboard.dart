import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/widgets/logout_confirmation_dialog.dart';
import 'package:madrasa_soffa/core/localization/locale_provider.dart';
import 'package:madrasa_soffa/features/dashboard/presentation/screens/teacher_my_classes_screen.dart';
import 'package:madrasa_soffa/features/attendance/presentation/screens/teacher_attendance_classes_screen.dart';
import 'package:madrasa_soffa/features/attendance/presentation/screens/admin_attendance_screen.dart';
import 'package:madrasa_soffa/features/results/presentation/screens/teacher/teacher_marks_classes_screen.dart';
import 'package:madrasa_soffa/features/books/presentation/screens/teacher_lesson_progress_screen.dart';
import 'package:madrasa_soffa/features/auth/presentation/screens/profile_screen.dart';
import 'package:madrasa_soffa/features/calendar/presentation/screens/calendar_screen.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.appUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacher),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: l10n.profileNav,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
          _buildLanguageSelector(context),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: () => showLogoutConfirmationDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l10n.welcome}, ${user?.name ?? ""}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildDashboardCard(
                    context,
                    l10n.myStudents,
                    Icons.people,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TeacherMyClassesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDashboardCard(
                    context, 
                    l10n.myClasses, 
                    Icons.class_,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TeacherMyClassesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDashboardCard(
                    context,
                    l10n.takeAttendance,
                    Icons.check_circle_outline,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TeacherAttendanceClassesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDashboardCard(
                    context,
                    l10n.attendanceReports,
                    Icons.assessment_outlined,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminAttendanceScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDashboardCard(
                    context,
                    l10n.enterMarks,
                    Icons.edit_document,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TeacherMarksClassesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDashboardCard(
                    context,
                    l10n.bookProgress,
                    Icons.book,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TeacherLessonProgressScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDashboardCard(
                    context,
                    l10n.academicCalendar,
                    Icons.calendar_month,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CalendarScreen(isAdmin: false),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.language),
      onSelected: (Locale locale) {
        localeProvider.setLocale(locale);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
        const PopupMenuItem<Locale>(
          value: Locale('en'),
          child: Text('English'),
        ),
        const PopupMenuItem<Locale>(value: Locale('ur'), child: Text('اردو')),
        const PopupMenuItem<Locale>(
          value: Locale('ar'),
          child: Text('العربية'),
        ),
      ],
    );
  }

  Widget _buildDashboardCard(
    BuildContext context,
    String title,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          if (onTap != null) {
            onTap();
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.comingSoon)));
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).primaryColor),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
