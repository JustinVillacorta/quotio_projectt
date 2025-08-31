import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/auth_debugger.dart';
import '../auth/presentation/providers/auth_providers.dart';

class DebugPage extends ConsumerStatefulWidget {
  const DebugPage({super.key});

  @override
  ConsumerState<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends ConsumerState<DebugPage> {
  Map<String, dynamic>? debugInfo;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  Future<void> _checkUserStatus() async {
    setState(() => isLoading = true);
    final info = await AuthDebugger.checkUserStatus();
    setState(() {
      debugInfo = info;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Information'),
        backgroundColor: Colors.red.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riverpod User State',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    when(currentUser,
                      data: (user) => user != null
                          ? Text('User: ${user.displayName} (${user.email})')
                          : const Text('No user in Riverpod'),
                      loading: () => const Text('Loading...'),
                      error: (error, _) => Text('Error: $error'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Detailed Debug Info',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        IconButton(
                          onPressed: _checkUserStatus,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (debugInfo != null) ...[
                      Text('Status: ${debugInfo!['status']}'),
                      const SizedBox(height: 8),
                      if (debugInfo!['authUser'] != null) ...[
                        const Text('Firebase Auth User:', 
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('  UID: ${debugInfo!['authUser']['uid']}'),
                        Text('  Email: ${debugInfo!['authUser']['email']}'),
                        Text('  Display Name: ${debugInfo!['authUser']['displayName']}'),
                        Text('  Email Verified: ${debugInfo!['authUser']['emailVerified']}'),
                        const SizedBox(height: 8),
                      ],
                      if (debugInfo!['firestoreUser'] != null) ...[
                        const Text('Firestore User:', 
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('  Data: ${debugInfo!['firestoreUser']}'),
                      ] else ...[
                        const Text('Firestore User: NOT FOUND',
                            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (debugInfo != null && debugInfo!['authUser'] != null) ...[
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Danger Zone',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'If user exists in Auth but not in Firestore, you can delete the Auth user to allow re-registration:',
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Auth User'),
                              content: const Text(
                                'This will delete the current Firebase Auth user. '
                                'You will be signed out and can then try registering again. '
                                'Are you sure?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            final success = await AuthDebugger.deleteCurrentAuthUser();
                            if (success) {
                              await ref.read(authControllerProvider.notifier).signOut();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Auth user deleted successfully')),
                                );
                                _checkUserStatus();
                              }
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Delete Current Auth User'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget when<T>(
    AsyncValue<T> asyncValue, {
    required Widget Function(T data) data,
    required Widget Function() loading,
    required Widget Function(Object error, StackTrace stackTrace) error,
  }) {
    return asyncValue.when(
      data: data,
      loading: loading,
      error: error,
    );
  }
}
