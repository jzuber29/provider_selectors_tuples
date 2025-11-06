import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers

/// Global Provider using ChangeNotifier
class CounterProvider extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void inc() {
    _count++;
    notifyListeners();
  }

  void reset() {
    _count = 0;
    notifyListeners();
  }
}

/// Local Provider model 
class ThemeToggleProvider extends ChangeNotifier {
  bool _isDark = false;
  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}

//  MAIN APP 

void main() {
  runApp(
    /// Global Provider (available everywhere)
    ChangeNotifierProvider(
      create: (_) => CounterProvider(),
      child: const MyApp(),
    ),
  );
}

//  APP WIDGET

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    /// Using context.select shorthand to watch specific field
    final isDark = context.select<ThemeToggleProvider?, bool?>(
      (p) => p?.isDark,
    );

    return ChangeNotifierProvider(
      /// Local provider only for theme related data
      create: (_) => ThemeToggleProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: isDark == true ? ThemeData.dark() : ThemeData.light(),
        home: const HomeScreen(),
      ),
    );
  }
}

//  UI SCREEN 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Tuple (Dart Record) Example
  ({int a, int b}) getDoubleValues(int base) {
    return (a: base * 2, b: base * 3);
  }

  @override
  Widget build(BuildContext context) {
    /// Shorthand: context.watch() rebuilds widget when count changes
    final count = context.watch<CounterProvider>().count;

    /// Using a tuple/record
    final result = getDoubleValues(count);

    return Scaffold(
      appBar: AppBar(title: const Text("Provider + Selector + Tuples")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Consumer example
            Consumer<CounterProvider>(
              builder: (_, provider, __) =>
                  Text("Counter: ${provider.count}", style: const TextStyle(fontSize: 26)),
            ),

            const SizedBox(height: 20),

            /// Selector example (only rebuilds if `count` is even)
            Selector<CounterProvider, bool>(
              selector: (_, p) => p.count.isEven,
              builder: (_, isEven, __) => Text(
                "Count is Even? $isEven",
                style: const TextStyle(fontSize: 18, color: Colors.teal),
              ),
            ),

            const SizedBox(height: 20),

            Text("Tuple Result → double: ${result.a}, triple: ${result.b}"),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: () => context.read<CounterProvider>().inc(),
              child: const Text("Increment (read)"),
            ),

            ElevatedButton(
              onPressed: () => context.read<CounterProvider>().reset(),
              child: const Text("Reset"),
            ),

            const SizedBox(height: 40),

            /// LOCAL PROVIDER EXAMPLE
            Consumer<ThemeToggleProvider>(
              builder: (_, themeProvider, __) => Switch(
                value: themeProvider.isDark,
                onChanged: (_) => themeProvider.toggleTheme(),
              ),
            ),
            const Text("Toggle Dark / Light Theme"),
          ],
        ),
      ),
    );
  }
}
