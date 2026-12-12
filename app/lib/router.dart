import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'api/api.dart';
import 'auth/auth_controller.dart';
import 'screens/company_screen.dart';
import 'screens/customer_form_screen.dart';
import 'screens/customer_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/invoice_form_screen.dart';
import 'screens/invoice_screen.dart';
import 'screens/invoices_screen.dart';
import 'screens/job_form_screen.dart';
import 'screens/job_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/map_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/quote_form_screen.dart';
import 'screens/quote_screen.dart';
import 'screens/quotes_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/team_screen.dart';
import 'widgets/shell.dart';

/// Sends signed-out people to sign-in, and keeps workers to their jobs.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/jobs',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (auth.isLoading) return null;
      final session = auth.value;
      final path = state.matchedLocation;
      if (session == null) return path == '/sign-in' ? null : '/sign-in';
      if (path == '/sign-in' || path == '/') return '/jobs';
      final officeOnly =
          path.startsWith('/customers') ||
          path.startsWith('/quotes') ||
          path.startsWith('/invoices') ||
          path == '/team' ||
          path == '/jobs/new' ||
          path.endsWith('/edit');
      if (officeOnly && !session.managesWork) return '/jobs';
      if (path == '/company' && session.user.role != Role.owner) return '/jobs';
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/jobs'),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      ShellRoute(
        builder: (_, state, child) => AppShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/jobs',
            builder: (_, _) => const JobsScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const JobFormScreen()),
              GoRoute(
                path: ':id',
                builder: (_, state) => JobScreen(id: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => JobFormScreen(id: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/customers',
            builder: (_, _) => const CustomersScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const CustomerFormScreen()),
              GoRoute(
                path: ':id',
                builder: (_, state) => CustomerScreen(id: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => CustomerFormScreen(id: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/quotes',
            builder: (_, _) => const QuotesScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, _) => const QuoteFormScreen()),
              GoRoute(
                path: ':id',
                builder: (_, state) => QuoteScreen(id: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => QuoteFormScreen(id: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/invoices',
            builder: (_, _) => const InvoicesScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => InvoiceScreen(id: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => InvoiceFormScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(path: '/team', builder: (_, _) => const TeamScreen()),
          GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
          GoRoute(path: '/company', builder: (_, _) => const CompanyScreen()),
          GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
        ],
      ),
    ],
  );
});
