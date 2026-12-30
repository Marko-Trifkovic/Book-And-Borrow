import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'api/api_client.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_providers.dart';
import 'providers/loan_provider.dart';
import 'providers/member_providers.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

class BookBorrowApp extends StatelessWidget {
  final String apiBaseUrl;
  final String subtitle;
  final String requiredRole;
  final String wrongRoleMessage;
  final Widget home;
  final Widget? loginFooter;

  const BookBorrowApp({
    super.key,
    required this.apiBaseUrl,
    required this.subtitle,
    required this.requiredRole,
    required this.wrongRoleMessage,
    required this.home,
    this.loginFooter,
  });

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<ApiClient>(create: (BuildContext context) => ApiClient(apiBaseUrl)),
      ChangeNotifierProvider<AuthProvider>(
        create: (BuildContext context) =>
            AuthProvider(context.read<ApiClient>(), requiredRole: requiredRole, wrongRoleMessage: wrongRoleMessage),
      ),
      ChangeNotifierProvider(create: (BuildContext context) => BookProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => BookCopyProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => CategoryProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => AuthorProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => PublisherProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => CountryProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => CityProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => LoanProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => UserProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => NewsProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => ReviewProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => ReservationProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => FineProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => WishlistProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => NotificationProvider(context.read<ApiClient>())),
      ChangeNotifierProvider(create: (BuildContext context) => ChatProvider(context.read<ApiClient>())),
    ],
    child: Selector<AuthProvider, bool>(
      selector: (BuildContext context, AuthProvider auth) => auth.isLoggedIn,
      builder: (BuildContext context, bool isLoggedIn, Widget? child) => MaterialApp(
        // Novi ključ pravi novi Navigator, pa odjava zatvara i sve otvorene ekrane i dijaloge.
        key: ValueKey<bool>(isLoggedIn),
        title: 'Book & Borrow',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: const Locale('bs'),
        supportedLocales: const [Locale('bs')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: isLoggedIn ? home : LoginScreen(subtitle: subtitle, footer: loginFooter),
      ),
    ),
  );
}
