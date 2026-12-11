import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_system/app/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;
  bool _success = false;
  String? _emailError;
  String? _passwordError;

  // Tracks whether we're showing login or recovery
  bool _showRecovery = false;
  final _recoveryEmailController = TextEditingController();
  bool _recoverySent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _recoveryEmailController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    bool valid = true;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      _emailError = 'Ingresa un correo electrónico válido.';
      valid = false;
    }
    if (password.length < 8) {
      _passwordError = 'La contraseña debe tener al menos 8 caracteres.';
      valid = false;
    }

    setState(() {});
    if (!valid) return;

    setState(() { _loading = true; });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _success = true;
      });
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        context.go('/dashboard');
      });
    });
  }

  void _submitRecovery() {
    setState(() => _recoverySent = true);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: StockFlowColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Header
                      _buildHeader(cs),
                      // Card
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: Container(
                            decoration: BoxDecoration(
                              color: StockFlowColors.surfaceContainerLowest,
                              border: Border.all(color: StockFlowColors.outlineVariant),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(32),
                            child: _showRecovery
                                ? _buildRecoveryView(cs)
                                : _buildLoginView(cs),
                          ),
                        ),
                      ),
                      // Footer
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: StockFlowColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.inventory_2, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Text(
                'StockFlow',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: StockFlowColors.onSurface,
                ),
              ),
            ],
          ),
          const Text(
            'Control de inventario para PyMEs',
            style: TextStyle(
              fontSize: 13,
              color: StockFlowColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text(
            'StockFlow · Gestión práctica de inventario',
            style: TextStyle(fontSize: 13, color: StockFlowColors.onSurfaceVariant),
          ),
          Text(
            'Español (Latinoamérica) · Moneda GTQ',
            style: TextStyle(fontSize: 13, color: StockFlowColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginView(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Iniciar sesión',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: StockFlowColors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ingresa a tu tienda para consultar existencias y registrar movimientos.',
          style: TextStyle(fontSize: 14, color: StockFlowColors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),

        // Email field
        _buildLabel('Correo electrónico'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
            hintText: 'nombre@negocio.gt',
            prefixIcon: const Icon(Icons.mail_outlined, size: 18, color: StockFlowColors.outline),
            prefixIconConstraints: const BoxConstraints(minWidth: 42),
            errorText: _emailError,
            errorStyle: const TextStyle(fontSize: 0, height: 0),
          ),
        ),
        if (_emailError != null) ...[
          const SizedBox(height: 6),
          _buildFieldError(_emailError!),
        ],
        const SizedBox(height: 16),

        // Password field
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabel('Contraseña'),
            GestureDetector(
              onTap: () => setState(() {
                _showRecovery = true;
                _recoverySent = false;
                _recoveryEmailController.text = _emailController.text;
              }),
              child: const Text(
                '¿Olvidaste tu contraseña?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                  color: StockFlowColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            hintText: 'Ingresa tu contraseña',
            prefixIcon: const Icon(Icons.lock_outlined, size: 18, color: StockFlowColors.outline),
            prefixIconConstraints: const BoxConstraints(minWidth: 42),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 18,
                color: StockFlowColors.onSurfaceVariant,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            errorText: _passwordError,
            errorStyle: const TextStyle(fontSize: 0, height: 0),
          ),
        ),
        if (_passwordError != null) ...[
          const SizedBox(height: 6),
          _buildFieldError(_passwordError!),
        ],

        // Success banner
        if (_success) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: StockFlowColors.successContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: const [
                Icon(Icons.check_circle, size: 18, color: StockFlowColors.success),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sesión verificada. Redirigiendo a Productos...',
                    style: TextStyle(fontSize: 13, color: StockFlowColors.onSuccessContainer),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),
        FilledButton(
          onPressed: _loading ? null : _submitLogin,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Iniciar sesión'),
        ),
      ],
    );
  }

  Widget _buildRecoveryView(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Back button
        GestureDetector(
          onTap: () => setState(() => _showRecovery = false),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.arrow_back, size: 18, color: StockFlowColors.onSurfaceVariant),
              SizedBox(width: 4),
              Text(
                'Volver a iniciar sesión',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: StockFlowColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Recuperar contraseña',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: StockFlowColors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Te enviaremos un enlace temporal para restablecer tu acceso.',
          style: TextStyle(fontSize: 14, color: StockFlowColors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),

        _buildLabel('Correo electrónico'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _recoveryEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'nombre@negocio.gt',
            prefixIcon: Icon(Icons.mail_outlined, size: 18, color: StockFlowColors.outline),
            prefixIconConstraints: BoxConstraints(minWidth: 42),
          ),
        ),

        if (_recoverySent) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: StockFlowColors.successContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.mark_email_read_outlined, size: 18, color: StockFlowColors.success),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Si el correo existe en StockFlow, recibirás las instrucciones en unos minutos.',
                    style: TextStyle(fontSize: 13, color: StockFlowColors.onSuccessContainer),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),
        FilledButton(
          onPressed: _submitRecovery,
          child: const Text('Enviar enlace de recuperación'),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: StockFlowColors.onSurface,
      ),
    );
  }

  Widget _buildFieldError(String message) {
    return Row(
      children: [
        const Icon(Icons.error, size: 15, color: StockFlowColors.error),
        const SizedBox(width: 4),
        Text(
          message,
          style: const TextStyle(fontSize: 13, color: StockFlowColors.error),
        ),
      ],
    );
  }
}
