import 'package:flutter/material.dart';

class AmountKeyboard extends StatelessWidget {
  final String amount;
  final ValueChanged<String> onChanged;

  const AmountKeyboard({
    super.key,
    required this.amount,
    required this.onChanged,
  });

  void _onKeyPressed(String key) {
    String newAmount = amount;

    switch (key) {
      case '⌫':
        if (newAmount.length > 1) {
          newAmount = newAmount.substring(0, newAmount.length - 1);
        } else {
          newAmount = '0';
        }
        break;
      case '.':
        if (!newAmount.contains('.')) {
          newAmount = '$newAmount.';
        }
        break;
      default:
        // Handle decimal places: max 2
        if (newAmount.contains('.')) {
          final parts = newAmount.split('.');
          if (parts.length == 2 && parts[1].length >= 2) return;
        }
        // Handle leading zero
        if (newAmount == '0' && key != '.') {
          newAmount = key;
        } else {
          newAmount = '$newAmount$key';
        }
        // max digits before decimal
        if (!newAmount.contains('.') && newAmount.length > 8) return;
    }

    onChanged(newAmount);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        children: [
          for (final row in [
            ['7', '8', '9'],
            ['4', '5', '6'],
            ['1', '2', '3'],
            ['.', '0', '⌫'],
          ])
            Row(
              children: row.map((key) {
                return Expanded(
                  child: _KeyButton(
                    label: key,
                    onTap: () => _onKeyPressed(key),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDelete = label == '⌫';

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: isDelete
            ? Theme.of(context).colorScheme.errorContainer
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: isDelete
                ? const Icon(Icons.backspace_outlined)
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
