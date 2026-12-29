import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

// Yardım numarası: çocuk Yardım'a basıp ebeveyne internetten ulaşamazsa
// ekranında çıkan "Aileni ara" düğmesinin aradığı numara.

/// Ana sayfada, numara girilene kadar görünen hatırlatma.
class HelpPhoneReminder extends StatelessWidget {
  const HelpPhoneReminder({super.key, required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.warningSoft,
      borderColor: AppColors.warning,
      onTap: () => _editHelpPhone(context, child),
      child: Row(
        children: [
          const Icon(
            Icons.phone_in_talk_rounded,
            color: AppColors.warning,
            size: 28,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Yardım numarası ekleyin', style: text.titleMedium),
                Text(
                  'İnternet yokken Yardım\'a basılırsa çocuğunuz sizi '
                  'arayabilsin.',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// Ayarlar'daki satır.
class HelpPhoneTile extends StatelessWidget {
  const HelpPhoneTile({super.key, required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context) {
    final phone = child.helpPhone;
    return ListTile(
      leading: const Icon(Icons.phone_in_talk_outlined),
      title: Text('Yardım numarası · ${child.name}'),
      subtitle: Text(
        phone == null
            ? 'Ekli değil. İnternet yokken sizi arayamaz.'
            : CredentialRules.formatTrPhone(phone),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _editHelpPhone(context, child),
    );
  }
}

Future<void> _editHelpPhone(BuildContext context, ChildProfile child) =>
    showDialog<void>(
      context: context,
      builder: (_) => _HelpPhoneDialog(child: child),
    );

class _HelpPhoneDialog extends ConsumerStatefulWidget {
  const _HelpPhoneDialog({required this.child});

  final ChildProfile child;

  @override
  ConsumerState<_HelpPhoneDialog> createState() => _HelpPhoneDialogState();
}

class _HelpPhoneDialogState extends ConsumerState<_HelpPhoneDialog> {
  /// "0555 123 45 67" biçimindeki rakamlar.
  static const _digits = 11;

  late final _phone = TextEditingController(
    text: _local(
      widget.child.helpPhone ?? ref.read(authControllerProvider)?.phone,
    ),
  );
  bool _saving = false;
  String? _error;

  static String _local(String? e164) => e164?.replaceFirst('+90', '0') ?? '';

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  /// Kaydedilecek numara; geçersiz veya değişmemişse `null`.
  String? get _changed {
    final phone = CredentialRules.normalizeTrPhone(_phone.text);
    return phone == widget.child.helpPhone ? null : phone;
  }

  Future<void> _save(String phone) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(childRepositoryProvider)
          .updateHelpPhone(widget.child.id, phone)
          .timeout(const Duration(seconds: 10));
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Kaydedilemedi. İnternet bağlantınızı kontrol edin.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final changed = _changed;
    return AlertDialog(
      title: const Text('Yardım numarası'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.child.name} internet yokken Yardım\'a basarsa ekranında '
            '"Aileni ara" düğmesi çıkar ve bu numara aranır.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _phone,
            autofocus: true,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(_digits),
            ],
            decoration: InputDecoration(
              labelText: 'Cep telefonu',
              hintText: '05XX XXX XX XX',
              errorText: _error,
              errorMaxLines: 2,
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _saving || changed == null ? null : () => _save(changed),
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
