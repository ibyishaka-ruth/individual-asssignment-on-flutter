// COMPARISON OF DIFFERENT WAYS TO ACCESS PROVIDER STATE

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ============================================================================
// STATE CLASS
// ============================================================================

class Counter extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }
}

// ============================================================================
// METHOD 1: CONSUMER - REBUILDS ONLY CONSUMER SUBTREE
// ============================================================================

class Method1_Consumer extends StatelessWidget {
  const Method1_Consumer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<Counter>(
      builder: (context, counter, child) {
        // This builder function runs when state changes
        // Only this Consumer widget rebuilds, not parent
        return Text(
          'Count: ${counter.count}',
          style: const TextStyle(fontSize: 24),
        );
      },
    );
  }
}

// ============================================================================
// METHOD 2: CONTEXT.WATCH() - WATCH IN BUILD METHOD
// ============================================================================

class Method2_Watch extends StatelessWidget {
  const Method2_Watch({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Watch the provider - this widget rebuilds when state changes
    final counter = context.watch<Counter>();
    
    return Text(
      'Count: ${counter.count}',
      style: const TextStyle(fontSize: 24),
    );
  }
}

// Alternative: Watch and get value directly
class Method2_Watch_Direct extends StatelessWidget {
  const Method2_Watch_Direct({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the value directly - watch is implicit
    final count = context.watch<Counter>().count;
    
    return Text(
      'Count: $count',
      style: const TextStyle(fontSize: 24),
    );
  }
}

// ============================================================================
// METHOD 3: PROVIDER.OF - TRADITIONAL APPROACH
// ============================================================================

class Method3_ProviderOf extends StatelessWidget {
  const Method3_ProviderOf({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // listen: true means this widget rebuilds when state changes
    final counter = Provider.of<Counter>(context, listen: true);
    
    return Text(
      'Count: ${counter.count}',
      style: const TextStyle(fontSize: 24),
    );
  }
}

// Alternative: No rebuild
class Method3_ProviderOf_NoRebuild extends StatelessWidget {
  const Method3_ProviderOf_NoRebuild({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // listen: false means this widget does NOT rebuild
    final counter = Provider.of<Counter>(context, listen: false);
    
    return ElevatedButton(
      onPressed: () {
        counter.increment(); // Call method
        // Widget doesn't rebuild because listen: false
      },
      child: const Text('Increment'),
    );
  }
}

// ============================================================================
// METHOD 4: CONTEXT.READ() - FOR CALLBACKS AND METHODS ONLY
// ============================================================================

class Method4_Read extends StatelessWidget {
  const Method4_Read({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // read() gets the current value without listening
        // Use this to call methods, not to display values
        context.read<Counter>().increment();
        // This widget does NOT rebuild because read() doesn't trigger rebuilds
      },
      child: const Text('Increment'),
    );
  }
}

// ============================================================================
// COMPLETE EXAMPLE WITH ALL METHODS TOGETHER
// ============================================================================

class CompleteExample extends StatelessWidget {
  const CompleteExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Provider Access Methods')),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // ============================================================
                // METHOD 1: CONSUMER
                // ============================================================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          'METHOD 1: Consumer',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Consumer<Counter>(
                          builder: (context, counter, child) {
                            return Text(
                              'Count: ${counter.count}',
                              style: const TextStyle(fontSize: 24),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Only this Consumer rebuilds',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ============================================================
                // METHOD 2: CONTEXT.WATCH()
                // ============================================================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          'METHOD 2: context.watch()',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Count: ${context.watch<Counter>().count}',
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Entire widget rebuilds',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ============================================================
                // METHOD 3: PROVIDER.OF WITH LISTEN: TRUE
                // ============================================================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          'METHOD 3: Provider.of(listen: true)',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Count: ${Provider.of<Counter>(context, listen: true).count}',
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Traditional approach, entire widget rebuilds',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ============================================================
                // METHOD 4: CONTEXT.READ()
                // ============================================================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          'METHOD 4: context.read() - No Rebuild',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            // Use read() to call methods
                            // This widget does NOT rebuild
                            context.read<Counter>().increment();
                          },
                          child: const Text('Increment (No Widget Rebuild)'),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Button widget does NOT rebuild when state changes',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ============================================================
                // COMPARISON TABLE
                // ============================================================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COMPARISON TABLE:',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 15),
                        _comparisonRow(
                          'Consumer',
                          'Yes',
                          'Display values',
                          'Scoped rebuild',
                        ),
                        _comparisonRow(
                          'watch()',
                          'Yes',
                          'Display values',
                          'Widget rebuild',
                        ),
                        _comparisonRow(
                          'Provider.of(listen:true)',
                          'Yes',
                          'Display values',
                          'Widget rebuild',
                        ),
                        _comparisonRow(
                          'read()',
                          'No',
                          'Call methods',
                          'No rebuild',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ============================================================
                // WHEN TO USE EACH METHOD
                // ============================================================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'WHEN TO USE:',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        _whenToUseItem(
                          '✓ Consumer',
                          'Use when displaying state values\nEfficient - only rebuilds Consumer',
                        ),
                        _whenToUseItem(
                          '✓ context.watch()',
                          'Use when displaying state values\nSimpler syntax, rebuilds whole widget',
                        ),
                        _whenToUseItem(
                          '✓ Provider.of(listen:true)',
                          'Traditional approach\nUse only if familiar with older code',
                        ),
                        _whenToUseItem(
                          '✓ context.read()',
                          'Use to call methods\nUse in button callbacks',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _comparisonRow(String method, String rebuilds, String useFor,
      String performance) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              method,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(rebuilds),
          ),
          Expanded(
            flex: 2,
            child: Text(useFor),
          ),
          Expanded(
            flex: 2,
            child: Text(
              performance,
              style: TextStyle(color: Colors.green.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _whenToUseItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            description,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PERFORMANCE COMPARISON
// ============================================================================

/*
EFFICIENCY RANKING (Best to Worst):

1. Consumer - BEST
   - Only the Consumer widget rebuilds
   - Other parts of the app unaffected
   - Use this when you have large widget trees

2. watch() - GOOD
   - Entire widget tree rebuilds
   - Simple syntax
   - Use for smaller widgets

3. Provider.of(listen:true) - GOOD
   - Same as watch() but more verbose
   - Use if you prefer traditional style

4. read() - BEST for methods
   - No rebuild at all
   - Perfect for button callbacks
   - Must use this for calling methods

KEY POINTS:
✓ Always use Consumer for state display when possible
✓ Always use read() for method calls
✓ Never use watch() for method calls (wastes rebuilds)
✓ Never use read() to display state (widget won't update)
*/
