import 'dart:io';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/profile/profile_bloc.dart';
import 'package:arabic_tour/data/repositories/profile_repository.dart';
import 'package:arabic_tour/data/repositories/user_repository.dart';
import 'package:arabic_tour/ui/auth/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; 
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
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

  final storage = const FlutterSecureStorage();
  String? token = await storage.read(key: 'auth_token');
  String? role = await storage.read(key: 'user_role');

  if (token != null) {
    await Supabase.instance.client.auth.recoverSession(token);
  }
  
  runApp(MyApp(isLoggedIn: token != null, userRole: role));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? userRole;
  const MyApp({super.key, required this.isLoggedIn, this.userRole});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc(repository: AuthRepository())),
        BlocProvider(create: (context) => ProfileBloc(repository: ProfileRepository())),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginPage(),
      ),
    );
  }
}