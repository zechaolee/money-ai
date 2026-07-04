import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() {
    const primaryColor = Color(0xFF4CAF50);
    const expenseColor = Color(0xFFFF5722);
    const incomeColor = Color(0xFF4CAF50);

    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: primaryColor,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF212121),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF212121),
        ),
      ),

      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Color(0xFF9E9E9E),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      extensions: const [
        AppColors(
          primary: primaryColor,
          expense: expenseColor,
          income: incomeColor,
          background: Color(0xFFF5F5F5),
          card: Colors.white,
          textMain: Color(0xFF212121),
          textHint: Color(0xFF9E9E9E),
          divider: Color(0xFFE0E0E0),
          error: Color(0xFFF44336),
        ),
      ],
    );
  }
}

class AppColors extends ThemeExtension<AppColors> {
  final Color primary;
  final Color expense;
  final Color income;
  final Color background;
  final Color card;
  final Color textMain;
  final Color textHint;
  final Color divider;
  final Color error;

  const AppColors({
    required this.primary,
    required this.expense,
    required this.income,
    required this.background,
    required this.card,
    required this.textMain,
    required this.textHint,
    required this.divider,
    required this.error,
  });

  @override
  AppColors copyWith({
    Color? primary,
    Color? expense,
    Color? income,
    Color? background,
    Color? card,
    Color? textMain,
    Color? textHint,
    Color? divider,
    Color? error,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      expense: expense ?? this.expense,
      income: income ?? this.income,
      background: background ?? this.background,
      card: card ?? this.card,
      textMain: textMain ?? this.textMain,
      textHint: textHint ?? this.textHint,
      divider: divider ?? this.divider,
      error: error ?? this.error,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      income: Color.lerp(income, other.income, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      textMain: Color.lerp(textMain, other.textMain, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}
