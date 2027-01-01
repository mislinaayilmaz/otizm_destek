import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';

import 'typing.dart';

/// "E-posta veya telefon" alanı; hangisi olduğunu `CredentialRules.channelOf`
/// söyler.
class AccountField extends StatelessWidget {
  const AccountField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    // "@" ve rakamlar aynı klavyede.
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.username],
    autocorrect: false,
    enableSuggestions: false,
    inputFormatters: Typing.account,
    textInputAction: TextInputAction.next,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    decoration: InputDecoration(
      labelText: context.strings.accountField,
      prefixIcon: const Icon(Icons.person_outline_rounded),
    ),
  );
}
