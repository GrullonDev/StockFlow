import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/0.png',
                      height: 210,
                      width: 400,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l.appTitle,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(l.session, textAlign: TextAlign.center),
                  ),
                  FilledButton(
                    onPressed: () => context.go('/products'),
                    child: Text(l.enter),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
