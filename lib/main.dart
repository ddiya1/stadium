import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // REQUIRED
import 'package:provider/provider.dart';
import 'match_provider.dart';
import 'day_schedule_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => MatchProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Listen to provider to switch language of the whole app
    final provider = Provider.of<MatchProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stadium Manager',
      
      // -- Localization Setup --
      locale: Locale(provider.languageCode), // 'en' or 'ar'
      supportedLocales: [
        const Locale('en', ''),
        const Locale('ar', ''),
      ],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: provider.languageCode == 'ar' ? 'Cairo' : 'Roboto', // Optional: Use Cairo if you add the font
      ),
      home: DayScheduleScreen(),
    );
  }
}