import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_settings_a.dart';
import '../../../core/theme/aurora_settings_b.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_shake.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../hub_format.dart';
import '../models/data_export_request.dart';
import '../password_strength.dart';
import '../providers/account_repository_provider.dart';
import '../providers/settings_identity_provider.dart';
import '../settings_copy.dart';
import '../widgets/hub/settings_avatar.dart';
import '../widgets/hub/settings_page.dart';
import '../widgets/hub/settings_page_header.dart';
import '../widgets/hub/settings_top_bar.dart';
import '../widgets/profile/profile_devices_card.dart';
import '../widgets/profile/profile_locked_field.dart';
import '../widgets/profile/profile_password_section.dart';

/// Profile (kit: SettingsProfile): initial, name, locked email, password for
/// email sign-ins, and this device. Save is grey until the name changed or a
/// valid password change is filled in. Route: `/settings/profile`.
class SettingsProfileScreen extends ConsumerStatefulWidget {
  const SettingsProfileScreen({super.key});

  @override
  ConsumerState<SettingsProfileScreen> createState() =>
      _SettingsProfileScreenState();
}

class _SettingsProfileScreenState extends ConsumerState<SettingsProfileScreen> {
  late final TextEditingController _name;
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  bool _passwordOpen = false;
  SaveStatus _status = SaveStatus.idle;
  bool _signingOutOthers = false;
  final _formKey = GlobalKey<FormState>();
  final _nameShake = AuroraShakeController();
  final _currentShake = AuroraShakeController();
  final _newShake = AuroraShakeController();
  final _nameKey = GlobalKey();
  final _currentKey = GlobalKey();
  final _newKey = GlobalKey();

  /// Once Save has been tapped, the help lines follow what is typed.
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(profileNameProvider));
  }

  @override
  void dispose() {
    _nameShake.dispose();
    _currentShake.dispose();
    _newShake.dispose();
    _name.dispose();
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settings);
    }
  }

  String get _typedName => _name.text.trim();

  bool get _nameChanged {
    final typed = _typedName;
    return typed.isNotEmpty && typed != ref.read(profileNameProvider);
  }

  bool get _passwordReady =>
      _passwordOpen &&
      _current.text.isNotEmpty &&
      PasswordStrength.isValid(_next.text);

  /// The name differs from the saved one (an emptied name is a change that
  /// cannot be saved).
  bool get _nameEdited => _typedName != ref.read(profileNameProvider);

  bool get _passwordAttempt =>
      _passwordOpen && (_current.text.isNotEmpty || _next.text.isNotEmpty);

  bool get _dirty => _nameEdited || _passwordAttempt;

  String? get _nameError =>
      _typedName.isEmpty ? SettingsHubCopy.nameMissing : null;

  String? get _currentError => _passwordAttempt && _current.text.isEmpty
      ? SettingsHubCopy.currentPasswordMissing
      : null;

  String? get _newError =>
      _passwordAttempt && !PasswordStrength.isValid(_next.text)
      ? SettingsHubCopy.newPasswordShort
      : null;

  /// A6: help on each bad field; the first shakes and scrolls into view.
  void _showInvalid() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    final (shake, key) = _nameError != null
        ? (_nameShake, _nameKey)
        : _currentError != null
        ? (_currentShake, _currentKey)
        : (_newShake, _newKey);
    shake.shake();
    final field = key.currentContext;
    if (field == null) return;
    Scrollable.ensureVisible(
      field,
      curve: AuroraMotion.out,
      duration: AuroraMotion.of(context).jump(AuroraMotion.fade),
    );
  }

  void _changed([String? _]) => setState(() {
    if (_status != SaveStatus.saving) _status = SaveStatus.idle;
  });

  void _togglePassword() {
    setState(() {
      _passwordOpen = !_passwordOpen;
      _current.clear();
      _next.clear();
    });
  }

  Future<void> _save() async {
    if (_status == SaveStatus.saving || !_dirty) return;
    if (_nameError != null || _currentError != null || _newError != null) {
      _showInvalid();
      return;
    }
    final names = ref.read(profileNameProvider.notifier);
    final repository = ref.read(accountRepositoryProvider);
    final saveName = _nameChanged;
    final savePassword = _passwordReady;
    final typedName = _typedName;
    final current = _current.text;
    final next = _next.text;
    var passwordDone = false;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          if (saveName) {
            try {
              await names.saveName(typedName);
            } catch (_) {
              if (mounted) {
                SnackbarService.showError(context, SettingsHubCopy.saveFailed);
              }
              rethrow;
            }
          }
          if (savePassword) {
            try {
              await repository.changePassword(
                currentPassword: current,
                newPassword: next,
              );
              passwordDone = true;
            } on WrongCurrentPasswordException {
              if (mounted) {
                SnackbarService.showError(
                  context,
                  SettingsHubCopy.wrongPassword,
                );
              }
              rethrow;
            } catch (_) {
              if (mounted) {
                SnackbarService.showError(
                  context,
                  SettingsHubCopy.passwordFailed,
                );
              }
              rethrow;
            }
          }
          return SaveOutcome.saved;
        },
        onDone: () {
          if (!mounted) return;
          setState(() {
            if (passwordDone) {
              _passwordOpen = false;
              _current.clear();
              _next.clear();
            }
          });
          SnackbarService.showSuccess(
            context,
            passwordDone && !saveName
                ? SettingsHubCopy.passwordChanged
                : SettingsHubCopy.saved,
          );
        },
      );
    } catch (_) {
      // The snackbar for the failed write is already shown.
    }
  }

  Future<void> _signOutOthers() async {
    final repository = ref.read(accountRepositoryProvider);
    setState(() => _signingOutOthers = true);
    try {
      await repository.signOutOtherDevices();
      if (mounted) {
        SnackbarService.showSuccess(context, SettingsHubCopy.signedOutOthers);
      }
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, SettingsHubCopy.saveFailed);
      }
    } finally {
      if (mounted) setState(() => _signingOutOthers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final identity = ref.watch(profileIdentityProvider);
    final saved = ref.watch(profileNameProvider);
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return SettingsPage(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsTopBar(
              onBack: _back,
              trailing: SaveButton(
                label: SettingsCopy.save,
                compact: true,
                status: _status,
                onPressed: (_dirty || _status != SaveStatus.idle)
                    ? _save
                    : null,
              ),
            ),
            const SettingsPageHeader(
              eyebrow: SettingsCopy.eyebrow,
              title: SettingsCopy.profileTitle,
            ),
            gap,
            Align(
              alignment: Alignment.centerLeft,
              child: SettingsAvatar(
                initial: HubFormat.initial(saved),
                diameter: AuroraSettingsASizes.avatarLarge,
              ),
            ),
            gap,
            AuroraShake(
              key: _nameKey,
              controller: _nameShake,
              child: AuroraTextField(
                label: SettingsCopy.nameLabel,
                controller: _name,
                required: true,
                maxLength: AuroraSettingsBRules.nameMax,
                validator: (_) => _tried ? _nameError : null,
                onChanged: (v) {
                  _changed(v);
                  if (_tried) _formKey.currentState?.validate();
                },
              ),
            ),
            gap,
            ProfileLockedField(
              label: SettingsCopy.emailLabel,
              value: identity.email,
              helper: SettingsCopy.emailLocked,
            ),
            if (identity.usesPassword) ...[
              gap,
              ProfilePasswordSection(
                open: _passwordOpen,
                onToggle: _togglePassword,
                currentController: _current,
                newController: _next,
                onChanged: _changed,
                currentError: _tried ? _currentError : null,
                newError: _tried ? _newError : null,
                currentShake: _currentShake,
                newShake: _newShake,
                currentKey: _currentKey,
                newKey: _newKey,
              ),
            ],
            gap,
            ProfileDevicesCard(
              busy: _signingOutOthers,
              onSignOutOthers: _signOutOthers,
            ),
          ],
        ),
      ),
    );
  }
}
