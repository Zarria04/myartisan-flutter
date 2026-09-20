import 'package:flutter/material.dart';

class DropdownWithOther extends StatefulWidget {
  final String label;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const DropdownWithOther({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
  });

  @override
  State<DropdownWithOther> createState() => _DropdownWithOtherState();
}

class _DropdownWithOtherState extends State<DropdownWithOther> {
  String? _selected;
  final _autreController = TextEditingController();

  @override
  void dispose() {
    _autreController.dispose();
    super.dispose();
  }

  void _notify() {
    if (_selected == 'Autre') {
      widget.onChanged(_autreController.text.isEmpty ? null : _autreController.text);
    } else {
      widget.onChanged(_selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selected,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: widget.label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: [
            ...widget.options.map((o) => DropdownMenuItem(value: o, child: Text(o))),
            const DropdownMenuItem(value: 'Autre', child: Text('Autre (préciser)')),
          ],
          validator: (value) => value == null ? 'Champ requis' : null,
          onChanged: (value) {
            setState(() => _selected = value);
            _notify();
          },
        ),
        if (_selected == 'Autre') ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _autreController,
            decoration: InputDecoration(
              labelText: 'Précisez « ${widget.label} »',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            validator: (value) => (_selected == 'Autre' && (value == null || value.isEmpty))
                ? 'Précisez une valeur'
                : null,
            onChanged: (_) => _notify(),
          ),
        ],
      ],
    );
  }
}