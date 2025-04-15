import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'firebase_options.dart';
import 'src/features/auth/data/controllers/auth_controller.dart';
import 'src/features/auth/presentation/screens/login_screen.dart';
import 'src/features/splash/presentation/screens/splash_screen.dart';
import 'src/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'src/features/students/presentation/screens/load_students_screen.dart';
import 'src/features/students/presentation/screens/list_students_screen.dart';
import 'src/features/students/data/controllers/students_controller.dart';
import 'src/features/labs/data/controllers/lab_controller.dart';
import 'src/features/labs/presentation/screens/lab_sessions_screen.dart';
import 'src/features/labs/presentation/screens/create_lab_session_screen.dart';
import 'src/features/labs/presentation/screens/marks_entry_screen.dart';
import 'src/features/mids/data/controllers/mid_controller.dart';
import 'src/features/mids/presentation/screens/mid_sessions_screen.dart';
import 'src/features/mids/presentation/screens/create_mid_session_screen.dart';
import 'src/features/mids/presentation/screens/mid_marks_entry_screen.dart';
import 'src/features/mids/presentation/screens/mid_internals_screen.dart';
import 'src/features/assignments/data/controllers/assignment_controller.dart';
import 'src/features/assignments/presentation/screens/assignment_sessions_screen.dart';
import 'src/features/assignments/presentation/screens/create_assignment_session_screen.dart';
import 'src/features/assignments/presentation/screens/assignment_marks_entry_screen.dart';
import 'src/features/analytics/presentation/screens/analytics_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Get controllers
  Get.put(AuthController());
  Get.put(StudentsController());
  Get.put(LabController());
  Get.put(MidController());
  Get.put(AssignmentController());
  
  runApp(const MarkProPlus());
}

class MarkProPlus extends StatelessWidget {
  const MarkProPlus({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MarkPro+',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(
          name: '/dashboard',
          page: () => const DashboardScreen(),
        ),
        GetPage(
          name: '/load-students',
          page: () => const LoadStudentsScreen(),
        ),
        GetPage(
          name: '/list-students',
          page: () => const ListStudentsScreen(),
        ),
        GetPage(
          name: '/lab-sessions',
          page: () => const LabSessionsScreen(),
        ),
        GetPage(
          name: '/create-lab-session',
          page: () => const CreateLabSessionScreen(),
        ),
        GetPage(
          name: '/marks_entry',
          page: () {
            final args = Get.arguments as Map<String, dynamic>;
            return MarksEntryScreen(labId: args['labId']);
          },
        ),
        GetPage(
          name: '/mid-sessions',
          page: () => const MidSessionsScreen(),
        ),
        GetPage(
          name: '/create-mid-session',
          page: () => const CreateMidSessionScreen(),
        ),
        GetPage(
          name: '/mid-internals',
          page: () {
            final args = Get.arguments as Map<String, dynamic>;
            return MidInternalsScreen(midId: args['midId']);
          },
        ),
        GetPage(
          name: '/mid-marks-entry',
          page: () {
            final args = Get.arguments as Map<String, dynamic>;
            return MidMarksEntryScreen(midId: args['midId']);
          },
        ),
        GetPage(
          name: '/assignment-sessions',
          page: () => const AssignmentSessionsScreen(),
        ),
        GetPage(
          name: '/create-assignment-session',
          page: () => const CreateAssignmentSessionScreen(),
        ),
        GetPage(
          name: '/assignment-marks-entry',
          page: () {
            final args = Get.arguments as Map<String, dynamic>;
            return AssignmentMarksEntryScreen(assignmentId: args['assignmentId']);
          },
        ),
        GetPage(
          name: '/analytics',
          page: () => AnalyticsScreen(),
        ),
      ],
      home: FutureBuilder(
        future: Future.delayed(const Duration(seconds: 3)),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }
          return const AuthGate();
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<AuthController>(
      builder: (controller) {
        if (controller.user != null) {
          return const DashboardScreen();
        }
        
        return LoginScreen();
      },
      init: Get.find<AuthController>(),
    );
  }
}
