import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/auth/presentation/controllers/auth_controller.dart';
import 'package:sewlect/features/auth/presentation/state/auth_message_text.dart';
import 'package:sewlect/features/auth/presentation/state/auth_mode.dart';
import 'package:sewlect/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AuthPage extends ConsumerStatefulWidget {
  const new({required this.mode, required this.onSwitchMode, super.key});

  final AuthMode mode;
  final VoidCallback onSwitchMode;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  late final TextEditingController _email;
  late final TextEditingController _password;
  final FocusNode _passwordFocus = FocusNode();

  AuthController get _controller => ref.read(authControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    final form = ref.read(authControllerProvider);
    _email = TextEditingController(text: form.email)
      ..addListener(_emailChanged);
    _password = TextEditingController(text: form.password)
      ..addListener(_passwordChanged);
  }

  @override
  void dispose() {
    _email
      ..removeListener(_emailChanged)
      ..dispose();
    _password
      ..removeListener(_passwordChanged)
      ..dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _emailChanged() => _controller.changeEmail(_email.text);

  void _passwordChanged() => _controller.changePassword(_password.text);

  void _submit() => unawaited(_controller.submit(widget.mode));

  void _switchMode() {
    _controller.switchMode();
    widget.onSwitchMode();
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authControllerProvider);
    final l10n = context.l10n;
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final signIn = widget.mode == AuthMode.signIn;
    final formMessage = form.formMessage;

    final panel = GlassSurface(
      radius: theme.radii.panel,
      padding: EdgeInsets.all(spacing.s12),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SewlectTextField(
              label: l10n.authEmailLabel,
              controller: _email,
              error: form.emailMessage?.text(l10n),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            if (form.emailTaken)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SewlectButton.text(
                  label: l10n.authSignInInstead,
                  size: SewlectButtonSize.compact,
                  onPressed: _switchMode,
                ),
              ),
            SizedBox(height: spacing.s8),
            SewlectTextField.password(
              label: l10n.authPasswordLabel,
              showPasswordLabel: l10n.authShowPassword,
              hidePasswordLabel: l10n.authHidePassword,
              controller: _password,
              focusNode: _passwordFocus,
              error: form.passwordMessage?.text(l10n),
              textInputAction: TextInputAction.done,
              autofillHints: [
                if (signIn)
                  AutofillHints.password
                else
                  AutofillHints.newPassword,
              ],
              onSubmitted: (_) => _submit(),
            ),
            if (formMessage != null) ...[
              SizedBox(height: spacing.s8),
              Semantics(
                liveRegion: true,
                child: SewlectNotice(message: formMessage.text(l10n)),
              ),
            ],
            SizedBox(height: spacing.s12),
            SewlectButton.primary(
              label: signIn ? l10n.authSignIn : l10n.authCreateAccount,
              busy: form.submitting,
              busyLabel: signIn ? l10n.authSigningIn : l10n.authCreatingAccount,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = spacing.screenGutter;
            return SingleChildScrollView(
              padding: EdgeInsets.all(gutter),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, constraints.maxHeight - gutter * 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthBrandHeader(tagline: l10n.authTagline),
                    SizedBox(height: spacing.s20),
                    SizedBox(
                      height: theme.tape.thickness,
                      child: const MeasuringTape(),
                    ),
                    SizedBox(height: spacing.s20),
                    panel,
                    SizedBox(height: spacing.s8),
                    Center(
                      child: SewlectButton.text(
                        label: signIn
                            ? l10n.authToCreateAccount
                            : l10n.authToSignIn,
                        onPressed: _switchMode,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
