import 'package:go_router/go_router.dart';

import '../../features/about/about_page.dart';
import '../../features/contact/contact_page.dart';
import '../../features/favorites/favorites_page.dart';
import '../../features/home/home_page.dart';
import '../../features/properties/properties_page.dart';
import '../../features/property_detail/property_detail_page.dart';
import '../widgets/site_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => SiteShell(
        path: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/propriedades',
          builder: (context, state) => const PropertiesPage(),
        ),
        GoRoute(
          path: '/propriedades/:id',
          builder: (context, state) => PropertyDetailPage(
            propertyId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/favoritos',
          builder: (context, state) => const FavoritesPage(),
        ),
        GoRoute(
          path: '/sobre',
          builder: (context, state) => const AboutPage(),
        ),
        GoRoute(
          path: '/contacto',
          builder: (context, state) => const ContactPage(),
        ),
      ],
    ),
  ],
);
