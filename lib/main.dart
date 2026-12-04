import 'dart:io';
import 'dart:ui' as ui;
import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/profile/profile_bloc.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/qibla/qibla_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/core/widget/bottom_bar.dart';
import 'package:arabic_tour/data/repositories/destination_repository.dart';
import 'package:arabic_tour/data/repositories/favorite_repository.dart';
import 'package:arabic_tour/data/repositories/hotel_repository.dart';
import 'package:arabic_tour/data/repositories/maps_repository.dart';
import 'package:arabic_tour/data/repositories/mosque_repository.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'package:arabic_tour/data/repositories/profile_repository.dart';
import 'package:arabic_tour/data/repositories/qibla_repository.dart';
import 'package:arabic_tour/data/repositories/restaurant_repository.dart';
import 'package:arabic_tour/data/repositories/user_repository.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/auth/login_page.dart';
import 'package:arabic_tour/ui/hotel/home_admin_hotel.dart';
import 'package:arabic_tour/ui/hotel/home_user_hotel.dart';
import 'package:arabic_tour/ui/maps/maps_page.dart';
import 'package:arabic_tour/ui/onboarding/choose_language.dart';
import 'package:arabic_tour/ui/onboarding/welcome.dart';
import 'package:arabic_tour/ui/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = MyHttpOverrides();

  await initializeDateFormatting('id_ID', null);
  Intl.defaultLocale = 'id_ID';

  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  final directory = await getApplicationDocumentsDirectory();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(directory.path),
  );

  const storage = FlutterSecureStorage();
  String? token = await storage.read(key: 'auth_token');
  String? role = await storage.read(key: 'user_role');

  if (token != null) {
    try {
      await Supabase.instance.client.auth.recoverSession(token);
    } catch (e) {
      await storage.delete(key: 'auth_token');
      token = null;
    }
  }

  runApp(MyApp(isLoggedIn: token != null, userRole: role));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? userRole;
  const MyApp({super.key, required this.isLoggedIn, this.userRole});

  Widget _initialScreen() {
    if (isLoggedIn || Supabase.instance.client.auth.currentSession != null) {
      return const MainNavigationScreen();
    }
    return const ChooseLanguagePage();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc(repository: AuthRepository())),
        BlocProvider(create: (context) => ProfileBloc(repository: ProfileRepository())),
        BlocProvider(create: (context) => LanguageBloc()),
        BlocProvider(create: (context) => MapsBloc(mapsRepository: MapsRepository(),)..add(const LoadMapsData())),
        BlocProvider(create: (context)=> HotelBloc(repository: HotelRepository())),
        BlocProvider(create: (context) => PrayerTodayBloc(repository: PrayerRepository())),
        BlocProvider(create:(context) => QiblaBloc(repository: QiblaRepository()),),
        BlocProvider(create: (context) => DestinationBloc(repository: DestinationRepository())),
        BlocProvider(
          create: (context) =>
              FavoriteBloc(repository: FavoriteRepository())..add(LoadFavorites()),
        ),
        BlocProvider(create: (context) => MosqueBloc(repository: MosqueRepository())),
        BlocProvider(create: (context) => RestaurantBloc(repository: RestaurantRepository())),
      ],
      child: BlocBuilder<LanguageBloc, LanguageState>(
        builder: (context, languageState) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: languageState.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('id', ''),
              Locale('en', ''),
              Locale('ar', ''),
            ],
            builder: (context, child) {
              return Directionality(
                textDirection: languageState.locale.languageCode == 'ar'
                    ? ui.TextDirection.rtl
                    : ui.TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: _initialScreen(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/home': (context) => const ProfilePage(),
              '/maps': (context) => const MapsPage(),
              '/language': (context) => const ChooseLanguagePage(),
              '/welcome': (context) => const WelcomePage(),
              '/main': (context) => const MainNavigationScreen(),
              '/hoteluser':(context) => const HotelsHomeScreen(),
              '/hoteladmin':(context) => const ManageHotelsScreen()
            },
          );
        },
      ),
    );
  }
}