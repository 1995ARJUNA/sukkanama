import 'package:flutter/material.dart';

class PayslipViewerScreen extends StatelessWidget {
  final String payslipUrl;

  const PayslipViewerScreen({super.key, required this.payslipUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Payslip'),
      ),
      body: Center(
        child: payslipUrl.isEmpty
            ? const Text('No payslip available.')
            : InteractiveViewer( // Allows zooming and panning
                child: Image.network(
                  payslipUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(child: Text('Failed to load payslip image.'));
                  },
                ),
              ),
      ),
    );
  }
}
