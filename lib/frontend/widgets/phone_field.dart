import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';

import 'typing.dart';

/// Cep telefonu alanı: yalnızca "05XX XXX XX XX" yazılabilir.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.autofocus = false,
    this.error,
    this.onChanged,
  });

  final TextEditingController controller;
  final bool autofocus;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.phone,
    autofillHints: const [AutofillHints.telephoneNumber],
    inputFormatters: Typing.phone,
    decoration: InputDecoration(
      labelText: context.strings.mobilePhone,
      hintText: '05XX XXX XX XX',
      prefixIcon: const Icon(Icons.phone_iphone_rounded),
      errorText: error,
      errorMaxLines: 2,
    ),
    onChanged: onChanged,
  );
}
