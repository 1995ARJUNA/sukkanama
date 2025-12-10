import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sukkanama/core/services/connectivity_service.dart';

class NetworkAwareWidget extends StatelessWidget {
  final Widget child;

  const NetworkAwareWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StreamProvider<bool>(
      create: (context) => ConnectivityService().connectionStatus,
      initialData: true,
      child: Consumer<bool>(
        builder: (context, isConnected, _) {
          if (!isConnected) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'Please check your internet connection.',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            );
          }
          return child;
        },
      ),
    );
  }
}
