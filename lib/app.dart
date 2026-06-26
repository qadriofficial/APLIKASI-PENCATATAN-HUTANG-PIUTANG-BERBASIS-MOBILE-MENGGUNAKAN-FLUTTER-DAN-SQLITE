import 'package:debttrack/providers/transaction_provider.dart';
import 'package:debttrack/screens/splash_screen.dart';
import 'package:debttrack/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DebtTrackApp extends StatelessWidget {
  const DebtTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TransactionProvider()..loadTransactions(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'DebtTrack',
        theme: AppTheme.light(),
        home: const SplashScreen(),
      ),
    );
  }
}
