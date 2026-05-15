import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

class ContraseniaFormulario extends StatefulWidget {
  final String name;
  final String labelText;
  final String? Function(String?)? validator;

  const ContraseniaFormulario({
    super.key,
    required this.name,
    required this.labelText,
    this.validator,
  });

  @override
  State<ContraseniaFormulario> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<ContraseniaFormulario> {
  bool _ocultar = true;

  @override
  Widget build(BuildContext context) {
    return FormBuilderTextField(
      name: widget.name,
      obscureText: _ocultar,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: widget.labelText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _ocultar = !_ocultar;
            });
          },
          icon: Icon(
            _ocultar ? Icons.visibility_off : Icons.visibility,
          ),
        ),
      ),
    );
  }
}
