import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/check_email_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/documents/models/document_renewal.dart';
import '../../features/documents/screens/document_categories_screen.dart';
import '../../features/documents/screens/document_detail_screen.dart';
import '../motion/routes/aurora_card_page.dart';
import '../motion/routes/aurora_page.dart';
import '../motion/routes/aurora_search_page.dart';
import '../motion/routes/aurora_step_page.dart';
import '../motion/routes/card_origin.dart';
import '../motion/routes/tab_stack.dart';
import '../../features/documents/screens/document_search_screen.dart';
import '../../features/documents/screens/document_upload_screen.dart';
import '../../features/documents/screens/documents_expiring_screen.dart';
import '../../features/documents/screens/documents_screen.dart';
import '../../features/maintenance/models/maintenance_task.dart';
import '../../features/maintenance/screens/maintenance_screen.dart';
import '../../features/maintenance/screens/task_detail_screen.dart';
import '../../features/maintenance/screens/task_history_screen.dart';
import '../../features/maintenance/screens/task_log_screen.dart';
import '../../features/maintenance/screens/home_reminders_screen.dart';
import '../../features/maintenance/screens/task_form_screen.dart';
import '../../features/maintenance/screens/task_review_screen.dart';
import '../../features/maintenance/screens/tasks_all_year_screen.dart';
import '../../features/dev/screens/dev_screen.dart';
import '../../features/dev/screens/motion_gallery_screen.dart';
import '../../features/emergency/models/emergency_contact.dart';
import '../../features/emergency/models/insurance_policy.dart';
import '../../features/emergency/screens/contact_detail_screen.dart';
import '../../features/emergency/screens/contact_form_screen.dart';
import '../../features/emergency/screens/contacts_list_screen.dart';
import '../../features/emergency/screens/emergency_hub_screen.dart';
import '../../features/emergency/screens/insurance_form_screen.dart';
import '../../features/emergency/screens/insurance_list_screen.dart';
import '../../features/emergency/screens/shutoff_detail_screen.dart';
import '../../features/emergency/screens/shutoff_sheet_host_screen.dart';
import '../motion/emergency_page.dart';
import '../../features/home_profile/models/appliance_form_route.dart';
import '../../features/home_profile/models/item_ref.dart';
import '../../features/home_profile/screens/appliance_detail_screen.dart';
import '../../features/home_profile/screens/appliance_form_screen.dart';
import '../../features/home_profile/screens/appliances_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/report/screens/report_builder_screen.dart';
import '../../features/report/screens/report_preview_screen.dart';
import '../../features/home_profile/screens/item_photos_screen.dart';
import '../../features/home_profile/screens/item_reminders_screen.dart';
import '../../features/home_profile/screens/item_tasks_screen.dart';
import '../../features/home_profile/screens/home_edit_screen.dart';
import '../../features/home_profile/screens/home_lifespan_screen.dart';
import '../../features/home_profile/screens/home_profile_screen.dart';
import '../../features/home_profile/screens/scan_flow_screen.dart';
import '../../features/home_profile/screens/system_detail_screen.dart';
import '../../features/projects/models/project.dart';
import '../../features/projects/models/project_budget_item.dart';
import '../../features/projects/models/project_phase.dart';
import '../../features/projects/screens/budget_item_form_screen.dart';
import '../../features/projects/screens/budget_category_screen.dart';
import '../../features/projects/screens/contractor_detail_screen.dart';
import '../../features/projects/screens/pair_maker_screen.dart';
import '../../features/projects/screens/photo_comparison_screen.dart';
import '../../features/projects/screens/project_done_screen.dart';
import '../../features/projects/screens/project_link_docs_screen.dart';
import '../../features/projects/screens/project_next_steps_screen.dart';
import '../../features/projects/screens/projects_finished_screen.dart';
import '../../features/projects/screens/phase_form_screen.dart';
import '../../features/projects/screens/phases_screen.dart';
import '../../features/projects/screens/project_budget_screen.dart';
import '../../features/projects/screens/project_contractors_screen.dart';
import '../../features/projects/screens/project_detail_screen.dart';
import '../../features/projects/screens/project_documents_screen.dart';
import '../../features/projects/screens/project_form_screen.dart';
import '../../features/projects/screens/project_journal_screen.dart';
import '../../features/projects/screens/project_photos_screen.dart';
import '../../features/projects/screens/projects_screen.dart';
import '../../features/home_profile/screens/system_form_screen.dart';
import '../../features/home_profile/screens/systems_screen.dart';
import '../../features/onboarding/models/onboarding_models.dart';
import '../../features/onboarding/providers/onboarding_provider.dart';
import '../../features/onboarding/screens/checklist_screen.dart';
import '../../features/onboarding/screens/persona_screen.dart';
import '../../features/onboarding/screens/property_setup_screen.dart';
import '../../features/onboarding/screens/trial_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/settings/screens/settings_help_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/settings_profile_screen.dart';
import '../../features/settings/screens/settings_notifications_screen.dart';
import '../../features/settings/screens/settings_household_screen.dart';
import '../../features/settings/screens/settings_export_screen.dart';
import '../../features/settings/screens/settings_reminders_screen.dart';
import '../../features/subscription/screens/plan_screen.dart';
import '../../features/subscription/screens/premium_screen.dart';
import '../widgets/placeholder_screen.dart';
import 'app_shell.dart';

// ─── Route path constants ──────────────────────────────────────────────────

/// All named route paths used in the app.
///
/// Reference these constants when calling [context.go] or [context.push]
/// so path strings are never duplicated across the codebase.
abstract final class AppRoutes {
  // Auth
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const checkEmail = '/check-email';

  // Onboarding
  static const onboarding = '/onboarding';
  static const onboardingResume = '/onboarding/resume';
  static const onboardingPersona = '/onboarding/persona';
  static const onboardingProperty = '/onboarding/property';
  static const onboardingTrial = '/onboarding/trial';
  static const onboardingChecklist = '/onboarding/checklist';

  /// Saved-homes flow for shoppers. Placeholder until Sprint 10.
  static const shopAdd = '/shop/add';

  // Tab 0 — Home
  static const home = '/home';
  static const homeSystems = '/home/systems';
  static const homeSystemsAdd = '/home/systems/add';
  static const homeSystemDetail = '/home/systems/:systemId';
  static const homeSystemTasks = '/home/systems/:systemId/tasks';
  static const homeAppliances = '/home/appliances';
  static const homeAppliancesAdd = '/home/appliances/add';
  static const homeApplianceDetail = '/home/appliances/:applianceId';
  static const homeApplianceTasks = '/home/appliances/:applianceId/tasks';
  static const homeEdit = '/home/edit';
  static const homeLifespan = '/home/lifespan';
  static const homeReminders = '/home/reminders';
  static const homeProfile = '/home/profile';
  static const reportBuilder = '/home/report';
  static const reportPreview = '/home/report/preview';
  static const homeScan = '/home/scan';

  /// Notifications list behind the Home bell. Stub until Sprint 8.
  static const notifications = '/home/notifications';
  static const homeSystemPhotos = '/home/systems/:systemId/photos';
  static const homeAppliancePhotos = '/home/appliances/:applianceId/photos';
  static const homeSystemReminders = '/home/systems/:systemId/reminders';
  static const homeApplianceReminders =
      '/home/appliances/:applianceId/reminders';
  static const emergency = '/emergency';
  static const emergencyShutoffDetail = '/emergency/shutoffs/:type';
  static const emergencyContacts = '/emergency/contacts';
  static const emergencyContactsAdd = '/emergency/contacts/add';
  static const emergencyInsurance = '/emergency/insurance';
  static const emergencyInsuranceAdd = '/emergency/insurance/add';
  static const emergencyInsuranceEdit = '/emergency/insurance/edit/:policyId';
  // Sprint 4 additions (GoRoute entries are added by the integrator; static
  // segments such as `.../local/add` and `/contacts/add` must precede params).
  static const emergencyShutoffLocalAdd = '/emergency/shutoffs/:type/local/add';
  static const emergencyShutoffEdit = '/emergency/shutoffs/:type/edit';
  static const emergencyContactDetail = '/emergency/contacts/:contactId';
  static const emergencyContactEdit = '/emergency/contacts/:contactId/edit';

  // Tab 1 — Docs
  static const documents = '/documents';
  static const documentsUpload = '/documents/upload';
  static const documentsSearch = '/documents/search';
  static const documentsExpiring = '/documents/expiring';
  static const documentsCategories = '/documents/categories';
  static const documentDetail = '/documents/:documentId';

  // Tab 2 — Tasks
  static const maintenance = '/maintenance';
  static const maintenanceCreate = '/maintenance/create';

  /// The add-task form with a system or appliance already linked.
  static String maintenanceCreateFor(String itemId) =>
      '$maintenanceCreate?link=$itemId';
  static const maintenanceReview = '/maintenance/review';
  static const maintenanceAll = '/maintenance/all';
  static const maintenanceEditTask = '/maintenance/edit/:taskId';
  static const maintenanceTaskDetail = '/maintenance/:taskId';
  static const maintenanceCompleteTask = '/maintenance/complete/:taskId';
  static const maintenanceTaskHistory = '/maintenance/:taskId/history';

  // Tab 3 — Projects
  static const projects = '/projects';
  static const projectsCreate = '/projects/create';
  static const projectDetail = '/projects/:projectId';
  static const projectsEdit = '/projects/:projectId/edit';
  static const projectPhases = '/projects/:projectId/phases';
  static const projectPhaseCreate = '/projects/:projectId/phases/create';
  static const projectPhaseEdit = '/projects/:projectId/phases/:phaseId/edit';
  static const projectBudget = '/projects/:projectId/budget';
  static const projectBudgetCreate = '/projects/:projectId/budget/create';
  static const projectBudgetEdit = '/projects/:projectId/budget/:itemId/edit';
  static const projectPhotos = '/projects/:projectId/photos';
  static const projectNotes = '/projects/:projectId/notes';
  static const projectNotesCreate = '/projects/:projectId/notes/create';
  static const projectNotesEdit = '/projects/:projectId/notes/:noteId/edit';
  static const projectContractors = '/projects/:projectId/contractors';
  static const projectDocuments = '/projects/:projectId/documents';

  // Sprint 5 (Aurora). Constants only: the GoRoute entries are added when the
  // screens are wired. Ordering rules for that step: static segments before
  // params - `/projects/finished` before `/projects/:projectId`;
  // `budget/category/:category` and `budget/expense/new` before
  // `budget/:itemId/edit`; `photos/pairs/new` before `photos/pairs/:pairId`;
  // `documents/link` is a sibling of `documents`.
  static const projectsFinished = '/projects/finished';
  static const projectsNextSteps = '/projects/next-steps';
  static const projectFinished = '/projects/:projectId/finished';
  static const projectShare = '/projects/:projectId/share'; // Sprint 9 stub
  static const projectBudgetCategory =
      '/projects/:projectId/budget/category/:category';
  static const projectExpenseNew = '/projects/:projectId/budget/expense/new';
  static const projectPairNew = '/projects/:projectId/photos/pairs/new';
  static const projectPairDetail = '/projects/:projectId/photos/pairs/:pairId';
  static const projectPairEdit =
      '/projects/:projectId/photos/pairs/:pairId/edit';
  static const projectContractorDetail =
      '/projects/:projectId/contractors/:contractorId';
  static const projectDocumentsLink = '/projects/:projectId/documents/link';

  // Tab 4 — Settings
  static const settings = '/settings';
  static const settingsProfile = '/settings/profile';
  static const settingsNotifications = '/settings/notifications';
  static const settingsSubscription = '/settings/subscription';
  static const settingsPaywall = '/settings/subscription/paywall';
  static const settingsHousehold = '/settings/household';
  static const settingsExport = '/settings/export';
  static const settingsReminders = '/settings/reminders';
  static const settingsHelp = '/settings/help';

  // Debug builds only (Settings, Developer). Never registered in release.
  static const dev = '/dev';
  static const devMotion = '/dev/motion';

  /// Sprint 7 names for the Plan and Premium screens. They alias the existing
  /// paths on purpose (one path each, no duplicates); Tracks A and B use these.
  static const settingsPlan = settingsSubscription;
  static const settingsPremium = settingsPaywall;

  /// Routes that do not require an authenticated session.
  static const Set<String> _publicRoutes = {
    login,
    signup,
    forgotPassword,
    splash,
    welcome,
    checkEmail,
    onboarding,
    onboardingResume,
    onboardingPersona,
    onboardingProperty,
    onboardingTrial,
    onboardingChecklist,
  };

  /// Auth-only routes — authenticated users are redirected away from these.
  static const Set<String> _authOnlyRoutes = {
    login,
    signup,
    forgotPassword,
    splash,
    welcome,
    checkEmail,
  };

  /// Returns true when [path] does not require an authenticated session.
  static bool isPublic(String path) => _publicRoutes.contains(path);

  /// Returns true when an authenticated user should be redirected away.
  static bool isAuthOnly(String path) => _authOnlyRoutes.contains(path);
}

// ─── Page builder helper ───────────────────────────────────────────────────

/// Returns an [AuroraPage] (a [CupertinoPage] with token durations) for all
/// pushed routes.
///
/// Pass [fullscreenDialog: true] for create/edit form screens — they slide up
/// from the bottom (modal) instead of from the right.
Page<void> _buildPage(
  GoRouterState state,
  Widget child, {
  bool fullscreenDialog = false,
}) => AuroraPage<void>(
  key: state.pageKey,
  child: child,
  fullscreenDialog: fullscreenDialog,
);

/// A detail page that grows out of the card that opened it when the caller
/// passed a [CardOrigin] as `extra`; otherwise the same as [_buildPage].
Page<void> _buildCardPage(GoRouterState state, Widget child) {
  final origin = state.extra;
  if (origin is! CardOrigin) return _buildPage(state, child);
  return AuroraCardPage<void>(
    key: state.pageKey,
    child: child,
    origin: origin.rect,
  );
}

/// An onboarding step page (horizontal shared axis).
Page<void> _buildStepPage(GoRouterState state, Widget child, int index) =>
    AuroraStepPage<void>(key: state.pageKey, child: child, index: index);

/// The Developer routes: registered in debug builds only, and each one
/// redirects home if it is ever reached otherwise.
List<RouteBase> _devRoutes() {
  if (!kDebugMode) return const [];
  String? releaseGuard(BuildContext _, GoRouterState _) =>
      kDebugMode ? null : AppRoutes.home;
  return [
    GoRoute(
      path: AppRoutes.dev,
      redirect: releaseGuard,
      pageBuilder: (_, state) => _buildPage(state, const DevScreen()),
    ),
    GoRoute(
      path: AppRoutes.devMotion,
      redirect: releaseGuard,
      pageBuilder: (_, state) => _buildPage(state, const MotionGalleryScreen()),
    ),
  ];
}

/// Page for `/emergency/**`: no transition in either direction, no haptics
/// (R6). Never use [_buildPage] for an Emergency route.
EmergencyPage<void> _buildEmergencyPage(
  GoRouterState state,
  Widget child, {
  bool fullscreenDialog = false,
}) => EmergencyPage<void>(
  key: state.pageKey,
  child: child,
  fullscreenDialog: fullscreenDialog,
);

/// The Emergency route and its sub-routes. Every page is a hard cut with
/// haptics silenced (R6, `EmergencyPage`). Public so the R6 test builds the
/// real route table.
GoRoute buildEmergencyRoute() => GoRoute(
  path: AppRoutes.emergency,
  pageBuilder: (_, state) =>
      _buildEmergencyPage(state, const EmergencyHubScreen()),
  routes: [
    GoRoute(
      path: 'shutoffs/:type',
      pageBuilder: (_, state) => _buildEmergencyPage(
        state,
        ShutoffDetailScreen(utilityType: state.pathParameters['type']!),
      ),
      routes: [
        GoRoute(
          path: 'edit',
          pageBuilder: (_, state) => _buildEmergencyPage(
            state,
            ShutoffSheetHostScreen.setup(
              utilityType: state.pathParameters['type']!,
            ),
            fullscreenDialog: true,
          ),
        ),
        GoRoute(
          path: 'local/add',
          pageBuilder: (_, state) => _buildEmergencyPage(
            state,
            ShutoffSheetHostScreen.localAdd(
              utilityType: state.pathParameters['type']!,
            ),
            fullscreenDialog: true,
          ),
        ),
      ],
    ),
    GoRoute(
      path: 'contacts',
      pageBuilder: (_, state) =>
          _buildEmergencyPage(state, const ContactsListScreen()),
      routes: [
        GoRoute(
          path: 'add',
          name: 'contact-add',
          pageBuilder: (_, state) => _buildEmergencyPage(
            state,
            ContactFormScreen(
              existingContact: state.extra as EmergencyContact?,
            ),
            fullscreenDialog: true,
          ),
        ),
        // After 'add': a param segment would swallow it.
        GoRoute(
          path: ':contactId',
          pageBuilder: (_, state) => _buildEmergencyPage(
            state,
            ContactDetailScreen(contactId: state.pathParameters['contactId']!),
          ),
          routes: [
            GoRoute(
              path: 'edit',
              pageBuilder: (_, state) => _buildEmergencyPage(
                state,
                ContactFormScreen(
                  contactId: state.pathParameters['contactId']!,
                ),
                fullscreenDialog: true,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: 'insurance',
      pageBuilder: (_, state) =>
          _buildEmergencyPage(state, const InsuranceListScreen()),
      routes: [
        GoRoute(
          path: 'add',
          name: 'insurance-add',
          pageBuilder: (_, state) => _buildEmergencyPage(
            state,
            const InsuranceFormScreen(),
            fullscreenDialog: true,
          ),
        ),
        GoRoute(
          path: 'edit/:policyId',
          // A deep link carries no policy: show the list.
          redirect: (_, state) => state.extra is InsurancePolicy
              ? null
              : AppRoutes.emergencyInsurance,
          pageBuilder: (_, state) => _buildEmergencyPage(
            state,
            InsuranceFormScreen(existingPolicy: state.extra as InsurancePolicy),
            fullscreenDialog: true,
          ),
        ),
      ],
    ),
  ],
);

/// The Add / Edit appliance screen for a route's `extra` (an appliance to edit,
/// a scan to prefill from, a suggestion chip, or nothing).
Widget _applianceForm(Object? extra) {
  final args = ApplianceFormRoute.fromExtra(extra);
  return ApplianceFormScreen(
    existing: args.existing,
    prefill: args.prefill,
    suggestion: args.suggestion,
  );
}

// ─── Router provider ───────────────────────────────────────────────────────

/// The single [GoRouter] instance for the app.
///
/// Watches [isAuthenticatedProvider] so the redirect callback re-evaluates
/// whenever authentication state changes without a manual router refresh.
final routerProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);

  return GoRouter(
    // Feeds navigation breadcrumbs and screen-load transactions to Sentry.
    // It reads route.settings.name, which go_router fills from GoRoute.name
    // and otherwise falls back to the path segment — hence the explicit names
    // on routes whose segment ('create', 'add', 'tasks', 'edit') repeats.
    observers: [SentryNavigatorObserver()],
    // Cold start lands on Welcome under the launch arch (A1/A2), which
    // replaced the splash; signed-in users are redirected off it (it is an
    // auth-only route) and land on Home.
    initialLocation: AppRoutes.welcome,
    debugLogDiagnostics: false,

    redirect: (_, state) {
      final path = state.matchedLocation;
      final goingToPublic = AppRoutes.isPublic(path);

      // Unauthenticated user accessing a protected route → send to login.
      if (!isAuthenticated && !goingToPublic) {
        return AppRoutes.login;
      }

      // Authenticated user on a login/signup route → send to home.
      if (isAuthenticated && AppRoutes.isAuthOnly(path)) {
        return AppRoutes.home;
      }

      return null;
    },

    routes: [
      // ── Root redirect ────────────────────────────────────────────────────
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),

      // ── Auth routes (no shell) ───────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, state) => _buildPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (_, state) => _buildPage(state, const SignupScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (_, state) =>
            _buildPage(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        // The launch arch replaced the splash screen (Caleb, 2026-11-20);
        // an old link to it lands on Welcome.
        path: AppRoutes.splash,
        redirect: (_, _) => AppRoutes.welcome,
      ),
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder: (_, state) => _buildPage(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.checkEmail,
        pageBuilder: (_, state) => _buildPage(
          state,
          CheckEmailScreen(email: state.extra as String? ?? ''),
        ),
      ),

      // ── Onboarding routes (no shell) ─────────────────────────────────────
      GoRoute(
        path: AppRoutes.onboarding,
        redirect: (_, _) => AppRoutes.onboardingResume,
      ),
      // Entry point for onboarding: sends the user to the furthest step they
      // reached. Back buttons go to a step directly, never through here.
      GoRoute(
        path: AppRoutes.onboardingResume,
        redirect: (_, _) async {
          final progress = await ref.read(onboardingProgressProvider.future);
          return switch (progress.stage) {
            OnbStage.persona => AppRoutes.onboardingPersona,
            OnbStage.property => AppRoutes.onboardingProperty,
            OnbStage.trial => AppRoutes.onboardingTrial,
            OnbStage.checklist => AppRoutes.onboardingChecklist,
          };
        },
      ),
      GoRoute(
        path: AppRoutes.onboardingPersona,
        pageBuilder: (_, state) =>
            _buildStepPage(state, const OnbPersonaScreen(), 0),
      ),
      GoRoute(
        path: AppRoutes.onboardingChecklist,
        pageBuilder: (_, state) =>
            _buildStepPage(state, const OnbChecklistScreen(), 3),
      ),
      GoRoute(
        path: AppRoutes.shopAdd,
        pageBuilder: (_, state) => _buildPage(
          state,
          const PlaceholderScreen(name: 'Saved homes (coming soon)'),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboardingProperty,
        pageBuilder: (_, state) =>
            _buildStepPage(state, const PropertySetupScreen(), 1),
      ),
      GoRoute(
        path: AppRoutes.onboardingTrial,
        pageBuilder: (_, state) =>
            _buildStepPage(state, const TrialScreen(), 2),
      ),

      // ── Developer (debug builds only) ────────────────────────────────────
      ..._devRoutes(),

      // ── Shell — five tabs with persistent state ──────────────────────────
      StatefulShellRoute(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (_, navigationShell, children) =>
            AuroraTabStack(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          // ── Tab 0: Home ────────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'systems',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SystemsScreen()),
                    routes: [
                      GoRoute(
                        path: 'add',
                        name: 'system-add',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          SystemFormScreen.fromExtra(state.extra),
                          fullscreenDialog: true,
                        ),
                      ),
                      GoRoute(
                        path: ':systemId',
                        pageBuilder: (_, state) => _buildCardPage(
                          state,
                          SystemDetailScreen(
                            systemId: state.pathParameters['systemId']!,
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: 'tasks',
                            name: 'system-tasks',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ItemTasksScreen(
                                item: ItemRef.system(
                                  state.pathParameters['systemId']!,
                                ),
                              ),
                            ),
                          ),
                          GoRoute(
                            path: 'photos',
                            name: 'system-photos',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ItemPhotosScreen(
                                item: ItemRef.system(
                                  state.pathParameters['systemId']!,
                                ),
                              ),
                            ),
                          ),
                          GoRoute(
                            path: 'reminders',
                            name: 'system-reminders',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ItemRemindersScreen(
                                item: ItemRef.system(
                                  state.pathParameters['systemId']!,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'appliances',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const AppliancesScreen()),
                    routes: [
                      GoRoute(
                        path: 'add',
                        name: 'appliance-add',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          _applianceForm(state.extra),
                          fullscreenDialog: true,
                        ),
                      ),
                      GoRoute(
                        path: ':applianceId',
                        pageBuilder: (_, state) => _buildCardPage(
                          state,
                          ApplianceDetailScreen(
                            applianceId: state.pathParameters['applianceId']!,
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: 'tasks',
                            name: 'appliance-tasks',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ItemTasksScreen(
                                item: ItemRef.appliance(
                                  state.pathParameters['applianceId']!,
                                ),
                              ),
                            ),
                          ),
                          GoRoute(
                            path: 'photos',
                            name: 'appliance-photos',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ItemPhotosScreen(
                                item: ItemRef.appliance(
                                  state.pathParameters['applianceId']!,
                                ),
                              ),
                            ),
                          ),
                          GoRoute(
                            path: 'reminders',
                            name: 'appliance-reminders',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ItemRemindersScreen(
                                item: ItemRef.appliance(
                                  state.pathParameters['applianceId']!,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'profile',
                    name: 'home-profile',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const HomeProfileScreen()),
                  ),
                  GoRoute(
                    path: 'report',
                    name: 'report-builder',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      ReportBuilderScreen(
                        preselectProjectId: state.extra is String
                            ? state.extra! as String
                            : null,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'preview',
                        name: 'report-preview',
                        pageBuilder: (_, state) =>
                            _buildPage(state, const ReportPreviewScreen()),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'scan',
                    name: 'home-scan',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      ScanFlowScreen.fromExtra(state.extra),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: 'edit',
                    name: 'property-edit',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      const HomeEditScreen(),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: 'reminders',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const HomeRemindersScreen()),
                  ),
                  GoRoute(
                    path: 'lifespan',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const HomeLifespanScreen()),
                  ),
                  GoRoute(
                    path: 'notifications',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      const PlaceholderScreen(name: 'Notifications'),
                    ),
                  ),
                ],
              ),
              buildEmergencyRoute(),
            ],
          ),

          // ── Tab 1: Docs ────────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.documents,
                builder: (_, _) => const DocumentsScreen(),
                routes: [
                  // Static segments must precede parameterised ':documentId'.
                  GoRoute(
                    path: 'upload',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      DocumentUploadScreen(
                        renewDocumentId: state
                            .uri
                            .queryParameters[DocumentRenewal.queryParam],
                      ),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: 'search',
                    pageBuilder: (_, state) => AuroraSearchPage<void>(
                      key: state.pageKey,
                      child: const DocumentSearchScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'expiring',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const DocumentsExpiringScreen()),
                  ),
                  GoRoute(
                    path: 'categories',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const DocumentCategoriesScreen()),
                  ),
                  GoRoute(
                    path: ':documentId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      DocumentDetailScreen(
                        documentId: state.pathParameters['documentId']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ── Tab 2: Tasks ───────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.maintenance,
                builder: (_, _) => const MaintenanceScreen(),
                routes: [
                  // Static segments must come before parameterised ':taskId'.
                  GoRoute(
                    path: 'create',
                    name: 'task-create',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      TaskFormScreen(
                        initialLinkId: state.uri.queryParameters['link'],
                      ),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: 'all',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const TasksAllYearScreen()),
                  ),
                  GoRoute(
                    path: 'review',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const TaskReviewScreen()),
                  ),
                  GoRoute(
                    path: 'edit/:taskId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      TaskFormScreen(
                        existingTask: state.extra as MaintenanceTask?,
                        taskId: state.pathParameters['taskId'],
                      ),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: 'complete/:taskId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      TaskLogScreen(taskId: state.pathParameters['taskId']!),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: ':taskId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      TaskDetailScreen(taskId: state.pathParameters['taskId']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'history',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          TaskHistoryScreen(
                            taskId: state.pathParameters['taskId']!,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ── Tab 3: Projects ────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.projects,
                builder: (_, _) => const ProjectsScreen(),
                routes: [
                  // Static segments before the parameterised ':projectId'.
                  GoRoute(
                    path: 'create',
                    name: 'project-create',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      ProjectFormScreen(initialType: state.extra as String?),
                      fullscreenDialog: true,
                    ),
                  ),
                  GoRoute(
                    path: 'finished',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const ProjectsFinishedScreen()),
                  ),
                  GoRoute(
                    path: 'next-steps',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const ProjectNextStepsScreen()),
                  ),
                  GoRoute(
                    path: ':projectId',
                    pageBuilder: (_, state) => _buildPage(
                      state,
                      ProjectDetailScreen(
                        projectId: state.pathParameters['projectId']!,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        name: 'project-edit',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectFormScreen(
                            existingProject: state.extra as Project?,
                            projectId: state.pathParameters['projectId'],
                          ),
                          fullscreenDialog: true,
                        ),
                      ),
                      GoRoute(
                        path: 'finished',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectDoneScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                      ),
                      // Phases
                      GoRoute(
                        path: 'phases',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          PhasesScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: 'create',
                            name: 'phase-create',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              PhaseFormScreen(
                                projectId: state.pathParameters['projectId']!,
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                          GoRoute(
                            path: ':phaseId/edit',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              PhaseFormScreen(
                                projectId: state.pathParameters['projectId']!,
                                existingPhase: state.extra as ProjectPhase?,
                                phaseId: state.pathParameters['phaseId'],
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                        ],
                      ),
                      // Budget
                      GoRoute(
                        path: 'budget',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectBudgetScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: 'create',
                            name: 'budget-item-create',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              BudgetItemFormScreen(
                                projectId: state.pathParameters['projectId']!,
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                          GoRoute(
                            path: 'expense/new',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              BudgetItemFormScreen(
                                projectId: state.pathParameters['projectId']!,
                                defaultCategory:
                                    state.uri.queryParameters['category'],
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                          GoRoute(
                            path: 'category/:category',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              BudgetCategoryScreen(
                                projectId: state.pathParameters['projectId']!,
                                category: state.pathParameters['category']!,
                              ),
                            ),
                          ),
                          GoRoute(
                            path: ':itemId/edit',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              BudgetItemFormScreen(
                                projectId: state.pathParameters['projectId']!,
                                existingItem: state.extra as ProjectBudgetItem?,
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                        ],
                      ),
                      // Photos
                      GoRoute(
                        path: 'photos',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectPhotosScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                        routes: [
                          // 'new' before ':pairId'.
                          GoRoute(
                            path: 'pairs/new',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              PairMakerScreen(
                                projectId: state.pathParameters['projectId']!,
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                          GoRoute(
                            path: 'pairs/:pairId',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              PhotoComparisonScreen(
                                projectId: state.pathParameters['projectId']!,
                                pairId: state.pathParameters['pairId']!,
                              ),
                            ),
                          ),
                          GoRoute(
                            path: 'pairs/:pairId/edit',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              PairMakerScreen(
                                projectId: state.pathParameters['projectId']!,
                                pairId: state.pathParameters['pairId'],
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'notes',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectJournalScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'contractors',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectContractorsScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: ':contractorId',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ContractorDetailScreen(
                                projectId: state.pathParameters['projectId']!,
                                contractorId:
                                    state.pathParameters['contractorId']!,
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'documents',
                        pageBuilder: (_, state) => _buildPage(
                          state,
                          ProjectDocumentsScreen(
                            projectId: state.pathParameters['projectId']!,
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: 'link',
                            pageBuilder: (_, state) => _buildPage(
                              state,
                              ProjectLinkDocsScreen(
                                projectId: state.pathParameters['projectId']!,
                              ),
                              fullscreenDialog: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ── Tab 4: Settings ────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'profile',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SettingsProfileScreen()),
                  ),
                  GoRoute(
                    path: 'notifications',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SettingsNotificationsScreen()),
                  ),
                  GoRoute(
                    path: 'subscription',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const PlanScreen()),
                    routes: [
                      GoRoute(
                        path: 'paywall',
                        pageBuilder: (_, state) =>
                            _buildPage(state, const PremiumScreen()),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'help',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SettingsHelpScreen()),
                  ),
                  GoRoute(
                    path: 'household',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SettingsHouseholdScreen()),
                  ),
                  GoRoute(
                    path: 'reminders',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SettingsRemindersScreen()),
                  ),
                  GoRoute(
                    path: 'export',
                    pageBuilder: (_, state) =>
                        _buildPage(state, const SettingsExportScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
