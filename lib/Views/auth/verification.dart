import 'package:flutter/material.dart';
import 'package:zakkiyah_admin_app/Views/auth/onboarding_one.dart';

class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color themeTextColor = isDark ? Colors.white : Colors.black;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 40),
              Text(
                'Verify Your Code',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w500,
                  color: themeTextColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Please enter 4 digit code sent to your number',
                textAlign: TextAlign.center,
                style: TextStyle(color: themeTextColor),
              ),
              const SizedBox(height: 28),
              const _CodeRow(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF64D2F5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const OnboardingScreenOne(),
                      ),
                    );
                  },
                  child: const Text(
                    'Verify & Continue',
                    style: TextStyle(fontWeight: FontWeight.w400,fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {},
                child: Text('Resend Code', style: TextStyle(color: themeTextColor, fontWeight: FontWeight.w400,fontSize: 22),
              ),),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeRow extends StatefulWidget {
  const _CodeRow();

  @override
  State<_CodeRow> createState() => _CodeRowState();
}

class _CodeRowState extends State<_CodeRow> {
  final List<FocusNode> _focusNodes =
  List.generate(4, (_) => FocusNode());

  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());

  @override
  void dispose() {
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.isNotEmpty) {
      // Move to next field
      if (index < 3) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    } else {
      // Move back on delete
      if (index > 0) {
        FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Row(
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                cursorColor: Colors.black,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFFF2F5F8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) => _onChanged(value, index),
              ),
            ),
            if (index != 3) const SizedBox(width: 8),
          ],
        );
      }),
    );
  }
}
