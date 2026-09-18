import 'package:go_router/go_router.dart';

import '../presentation/daily_agenda_screen/daily_agenda_screen.dart';
import '../presentation/calendar_screen/calendar_screen.dart';
import '../presentation/tutors_screen/tutors_screen.dart';
import '../presentation/pets_screen/pets_screen.dart';
import '../presentation/services_screen/services_screen.dart';
import '../presentation/reports_screen/reports_screen.dart';
import '../widgets/app_scaffold.dart';

class AppRoutes {
  static const String initial = '/';
  static const String dailyAgendaScreen = '/agenda';
  static const String calendarScreen = '/calendar';
  static const String tutorsScreen = '/tutors';
  static const String petsScreen = '/pets';
  static const String servicesScreen = '/services';
  static const String reportsScreen = '/reports';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.dailyAgendaScreen,
  redirect: (context, state) {
    if (state.matchedLocation == AppRoutes.initial) {
      return AppRoutes.dailyAgendaScreen;
    }
    return null;
  },
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppScaffold(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dailyAgendaScreen,
              builder: (context, state) => const DailyAgendaScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.calendarScreen,
              builder: (context, state) => const CalendarScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.tutorsScreen,
              builder: (context, state) => const TutorsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.petsScreen,
              builder: (context, state) => const PetsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.servicesScreen,
              builder: (context, state) => const ServicesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.reportsScreen,
              builder: (context, state) => const ReportsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
