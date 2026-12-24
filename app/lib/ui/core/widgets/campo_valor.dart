import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CampoValor extends StatelessWidget {
  const CampoValor({
    super.key,
    required this.onChanged,
    this.inicial = '',
    this.erro,
    this.grande = false,
    this.rotulo = 'Valor',
    this.enabled = true,
    this.formatarCentavos = false,
  });

  final ValueChanged<String> onChanged;
  final String inicial, rotulo;
  final String? erro;
  final bool grande, enabled, formatarCentavos;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: inicial,
    enabled: enabled,
    onChanged: onChanged,
    keyboardType: TextInputType.numberWithOptions(decimal: !formatarCentavos),
    inputFormatters: [
      if (formatarCentavos)
        TextInputFormatter.withFunction(_formatarCentavos)
      else
        FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
    ],
    style: grande ? Theme.of(context).textTheme.headlineLarge : null,
    decoration: InputDecoration(
      labelText: rotulo,
      prefixText: 'R\$ ',
      errorText: erro,
    ),
    maxLength: formatarCentavos ? null : 24,
  );

  static TextEditingValue _formatarCentavos(
    TextEditingValue anterior,
    TextEditingValue atual,
  ) {
    if (!atual.composing.isCollapsed) return atual;

    final digitos = atual.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return TextEditingValue.empty;

    final valor = digitos.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (valor.length > 19) return anterior;
    if (valor == '0' && atual.text.length < anterior.text.length) {
      return TextEditingValue.empty;
    }

    final completo = valor.padLeft(3, '0');
    final separador = completo.length - 2;
    final texto =
        '${completo.substring(0, separador)},'
        '${completo.substring(separador)}';
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
