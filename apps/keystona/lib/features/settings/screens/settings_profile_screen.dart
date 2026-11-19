import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_settings_a.dart';
import '../../../core/theme/aurora_settings_b.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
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
  bool _saving = false;
  bool _signingOutOthers = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(profileNameProvider));
  }

  @override
  void dispose() {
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

  bool get _dirty => _nameChanged || _passwordReady;

  void _changed([String? _]) => setState(() {});

  void _togglePassword() {
    setState(() {
      _passwordOpen = !_passwordOpen;
      _current.clear();
      _next.clear();
    });
  }

  Future<void> _save() async {
    if (_saving || !_dirty) return;
    final names = ref.read(profileNameProvider.notifier);
    final repository = ref.read(accountRepositoryProvider);
    final saveName = _nameChanged;
    final savePassword = _passwordReady;
    setState(() => _saving = true);
    var failed = false;
    if (saveName) {
      try {
        await names.saveName(_typedName);
      } catch (_) {
        failed = true;
        if (mounted) {
          SnackbarService.showError(context, SettingsHubCopy.saveFailed);
        }
      }
    }
    var passwordDone = false;
    if (!failed && savePassword) {
      try {
        await repository.changePassword(
          currentPassword: _current.text,
          newPassword: _next.text,
        );
        passwordDone = true;
      } on WrongCurrentPasswordException {
        failed = true;
        if (mounted) {
          SnackbarService.showError(context, SettingsHubCopy.wrongPassword);
        }
      } catch (_) {
        failed = true;
        if (mounted) {
          SnackbarService.showError(context, SettingsHubCopy.passwordFailed);
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (passwordDone) {
        _passwordOpen = false;
        _current.clear();
        _next.clear();
      }
    });
    if (!failed) {
      SnackbarService.showSuccess(
        context,
        passwordDone && !saveName
            ? SettingsHubCopy.passwordChanged
            : SettingsHubCopy.saved,
      );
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsTopBar(
            onBack: _back,
            trailing: SaveButton(
              label: SettingsCopy.save,
              compact: true,
              loading: _saving,
              onPressed: _dirty ? _save : null,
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
          AuroraTextField(
            label: SettingsCopy.nameLabel,
            controller: _name,
            required: true,
            maxLength: AuroraSettingsBRules.nameMax,
            onChanged: _changed,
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
            ),
          ],
          gap,
          ProfileDevicesCard(
            busy: _signingOutOthers,
            onSignOutOthers: _signOutOthers,
          ),
        ],
      ),
    );
  }
}
