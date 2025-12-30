import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'routes/app_routes.dart';

void main() async {
  // WAJIB
  WidgetsFlutterBinding.ensureInitialized();

  // INIT SUPABASE
  await Supabase.initialize(
    url: 'https://xkvfsreirqdcpmremdac.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhrdmZzcmVpcnFkY3BtcmVtZGFjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY5MTkwODgsImV4cCI6MjA4MjQ5NTA4OH0.gsTjDIErkmXO5l_AKF7Qu-6My8mkuI_X--8LnWCtqmQ',
  );

  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barang Pinjaman',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      theme: ThemeData(fontFamily: 'Outfit'),
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
