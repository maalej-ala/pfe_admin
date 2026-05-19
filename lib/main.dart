import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/demandes/view/admin_page.dart';
import 'features/demandes/view_model/demande_view_model.dart';

void main() {
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DemandeViewModel()),
      ],
      child: MaterialApp(
        title: 'BankAdmin – Demandes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: 'Poppins',
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFF4F6EF7),
            surface: const Color(0xFF1A1D27),
          ),
          scaffoldBackgroundColor: const Color(0xFF0F1117),
        ),
        home: const AdminPage(),
      ),
    );
  }
}