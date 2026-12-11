import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Recovery is handled inside LoginScreen, redirect there
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go('/login');
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
