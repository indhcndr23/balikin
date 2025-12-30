import 'package:balikin/auth/register_page.dart';
import 'package:balikin/loans/pages/loan_detail_page.dart';
import 'package:balikin/onboarding/splash_page.dart';
import 'package:flutter/material.dart';
import '../auth/login_page.dart';
import '../loans/pages/loans_page.dart';
import '../loans/pages/add_loan_page.dart';

class AppRoutes {
  static const register = '/register';
  static const splash = '/';
  static const login = '/login';
  static const loans = '/loans';
  static const addLoan = '/add-loan';
  static const loanDetail = '/loan-detail';


  static Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case register:
      return MaterialPageRoute(builder: (_) => RegisterPage());

    case splash:
      return MaterialPageRoute(builder: (_) => const SplashPage());

    case login:
      return MaterialPageRoute(builder: (_) => LoginPage());

    case loans:
      return MaterialPageRoute(builder: (_) => const LoansPage());

    case addLoan:
      return MaterialPageRoute(builder: (_) => const AddLoanPage());

    case loanDetail:
      return MaterialPageRoute(
        builder: (_) => const LoanDetailPage(),
        settings: settings,
      );

    default:
      return MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Route tidak ditemukan')),
        ),
      );
  }
}

}
