// ALTERNATIVE PROVIDER PATTERNS AND EXAMPLES

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// BASE PROVIDER CLASSES


class CounterProvider extends ChangeNotifier {
  int _counter = 0;
  int get counter => _counter;

  void increment() {
    _counter++;
    notifyListeners();
  }

  void decrement() {
    _counter--;
    notifyListeners();
  }

  void reset() {
    _counter = 0;
    notifyListeners();
  }
}

// ============================================================================
// EXAMPLE 1: MULTIPLE PROVIDERS (User + Theme)
// ============================================================================

class UserProvider extends ChangeNotifier {
  String _userName = 'Guest';
  String get userName => _userName;

  void setUserName(String name) {
    _userName = name;
    notifyListeners();
  }
}

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}



// ============================================================================
// EXAMPLE 2: USING CONSUMER WITH CHILD PARAMETER
// Child parameter doesn't rebuild - efficient for static widgets
// ============================================================================

class Example2Widget extends StatelessWidget {
  const Example2Widget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CounterProvider>(
      // child parameter - doesn't rebuild
      child: const Text('This is static text'),
      builder: (context, counterProvider, staticChild) {
        return Column(
          children: [
            // This rebuilds
            Text('Count: ${counterProvider.counter}'),
            // staticChild doesn't rebuild
            staticChild!,
          ],
        );
      },
    );
  }
}

// ============================================================================
// EXAMPLE 3: SELECTOR - REBUILD ONLY IF SPECIFIC FIELD CHANGES
// Used when provider has multiple fields and you only care about one
// ============================================================================

class UserDetailProvider extends ChangeNotifier {
  String _name = 'John';
  int _age = 25;
  String _email = 'john@example.com';

  String get name => _name;
  int get age => _age;
  String get email => _email;

  void setName(String name) {
    _name = name;
    notifyListeners();
  }

  void setAge(int age) {
    _age = age;
    notifyListeners();
  }

  void setEmail(String email) {
    _email = email;
    notifyListeners();
  }
}

// Only rebuild when name changes, ignore age and email changes
class Example3Widget extends StatelessWidget {
  const Example3Widget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Selector<UserDetailProvider, String>(
      selector: (context, provider) => provider.name,
      builder: (context, name, child) {
        print('Rebuilding - Name changed to: $name');
        return Text('Name: $name');
      },
    );
  }
}

// ============================================================================
// EXAMPLE 4: PROVIDER WITH FUTURE (Loading data from API)
// ============================================================================

class DataProvider extends ChangeNotifier {
  String _data = '';
  bool _isLoading = false;
  String _error = '';

  String get data => _data;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchData() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      _data = 'Data from API';
      _error = '';
    } catch (e) {
      _error = 'Error: $e';
      _data = '';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

class Example4Widget extends StatefulWidget {
  const Example4Widget({Key? key}) : super(key: key);

  @override
  State<Example4Widget> createState() => _Example4WidgetState();
}

class _Example4WidgetState extends State<Example4Widget> {
  @override
  void initState() {
    super.initState();
    // Load data on widget creation
    Future.microtask(
      () => context.read<DataProvider>().fetchData(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const CircularProgressIndicator();
        }
        if (provider.error.isNotEmpty) {
          return Text('Error: ${provider.error}');
        }
        return Text('Data: ${provider.data}');
      },
    );
  }
}

// ============================================================================
// EXAMPLE 5: LAZY PROVIDER - Only creates provider when first accessed
// ============================================================================



class ExpensiveProvider extends ChangeNotifier {
  ExpensiveProvider() {
    print('ExpensiveProvider created - expensive operation done!');
  }

  String _value = 'Hello';
  String get value => _value;

  void setValue(String val) {
    _value = val;
    notifyListeners();
  }
}

// ============================================================================
// EXAMPLE 6: PROVIDER WITH CONTEXT.READ() - CALLING METHODS IN CALLBACKS
// ============================================================================

class Example6Widget extends StatelessWidget {
  const Example6Widget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display state using Consumer
            Consumer<CounterProvider>(
              builder: (context, provider, child) {
                return Text(
                  'Count: ${provider.counter}',
                  style: const TextStyle(fontSize: 32),
                );
              },
            ),
            const SizedBox(height: 20),

            // Call methods using context.read()
            ElevatedButton(
              onPressed: () {
                // read() doesn't trigger rebuild of this widget
                context.read<CounterProvider>().increment();
              },
              child: const Text('Increment'),
            ),

            // You can also use context.read() with more complex operations
            ElevatedButton(
              onPressed: () {
                final provider = context.read<CounterProvider>();
                // Do multiple operations
                provider.increment();
                provider.increment();
                // Only notifyListeners() called once will trigger rebuild
              },
              child: const Text('Increment Twice'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EXAMPLE 7: NESTED CONSUMER - When you need multiple providers
// ============================================================================

class Example7Widget extends StatelessWidget {
  const Example7Widget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Option 1: Nested Consumers
    return Consumer<CounterProvider>(
      builder: (context, counterProvider, child) {
        return Consumer<UserProvider>(
          builder: (context, userProvider, child) {
            return Column(
              children: [
                Text('User: ${userProvider.userName}'),
                Text('Counter: ${counterProvider.counter}'),
              ],
            );
          },
        );
      },
    );

    // Option 2: Using watch() - simpler
    /*
    return Column(
      children: [
        Text('User: ${context.watch<UserProvider>().userName}'),
        Text('Counter: ${context.watch<CounterProvider>().counter}'),
      ],
    );
    */
  }
}

// ============================================================================
// EXAMPLE 8: VALUE NOTIFIER PROVIDER - For simple values
// ============================================================================

// For very simple state (just a value, no methods), use ValueNotifier:
/*
ChangeNotifierProvider(
  create: (context) => ValueNotifier<int>(0),
  child: child,
)

// Access:
Consumer<ValueNotifier<int>>(
  builder: (context, counter, child) {
    return Text('Count: ${counter.value}');
  },
)

// Update:
context.read<ValueNotifier<int>>().value++;
*/

// ============================================================================
// EXAMPLE 9: COMBINING PROVIDERS - Computed State
// ============================================================================

class ComputedProvider extends ChangeNotifier {
  int _count1 = 0;
  int _count2 = 0;

  int get count1 => _count1;
  int get count2 => _count2;
  
  // Computed value - derived from other values
  int get total => _count1 + _count2;

  void increment1() {
    _count1++;
    notifyListeners();
  }

  void increment2() {
    _count2++;
    notifyListeners();
  }
}

class Example9Widget extends StatelessWidget {
  const Example9Widget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ComputedProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Text('Count 1: ${provider.count1}'),
            Text('Count 2: ${provider.count2}'),
            Text(
              'Total: ${provider.total}', // Derived/computed value
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================================
// EXAMPLE 10: DISPOSING RESOURCES
// ============================================================================

class TokenProvider extends ChangeNotifier {
  String _token = '';
  String get token => _token;

  Future<void> login(String username, String password) async {
    // Simulate login
    await Future.delayed(const Duration(seconds: 1));
    _token = 'token_${DateTime.now().millisecond}';
    notifyListeners();
  }

  @override
  void dispose() {
    // Clean up when provider is disposed
    _token = ''; // Clear token
    super.dispose();
  }
}

class Example10Widget extends StatelessWidget {
  const Example10Widget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<TokenProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            if (provider.token.isEmpty)
              ElevatedButton(
                onPressed: () async {
                  await provider.login('user', 'pass');
                },
                child: const Text('Login'),
              )
            else
              Column(
                children: [
                  Text('Logged in with token: ${provider.token}'),
                  ElevatedButton(
                    onPressed: () {
                      // Logout - clear token and dispose
                      provider.dispose();
                    },
                    child: const Text('Logout'),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
