import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:otizm_destek/backend/logic/verification_code.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// 6 haneli doğrulama kodu girişi: altı kutu görünür, tek bir alan yazar.
///
/// iOS, SMS ile gelen kodu klavyenin üstünde önerir (oneTimeCode).
class CodeInput extends StatefulWidget {
  const CodeInput({super.key, required this.onChanged, this.onCompleted});

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    setState(() {});
    widget.onChanged(value);
    if (value.length == VerificationCodePolicy.codeLength) {
      widget.onCompleted?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    const length = VerificationCodePolicy.codeLength;
    final value = _controller.text;

    return Semantics(
      label: context.strings.codeInputLabel(length),
      child: GestureDetector(
        onTap: _focus.requestFocus,
        child: Stack(
          children: [
            // Görünmez gerçek alan: klavye, yapıştırma ve SMS otomatik doldurma.
            Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: length,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _changed,
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color:
                              _focus.hasFocus &&
                                  i == value.length.clamp(0, length - 1)
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        i < value.length ? value[i] : '',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
