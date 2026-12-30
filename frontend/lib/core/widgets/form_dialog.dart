import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';

class Campo {
  final String chave;
  final String rotulo;
  final String? inicial;
  final bool obrigatorio;
  final int max;
  final bool simNao; // valor "true" ou "false"
  final bool senha; // oculta, não apara espaços e exige 8 caracteres
  final Map<String, String>? opcoes; // valor -> texto da lista
  final String? Function(String texto)? validar; // regra extra

  const Campo(
    this.chave,
    this.rotulo,
    this.max, {
    this.inicial,
    this.obrigatorio = true,
    this.simNao = false,
    this.senha = false,
    this.opcoes,
    this.validar,
  });
}

/// 49500000 -> 49500-000 (aceita valores antigos com traço).
String formatarCep(String cep) {
  final n = cep.replaceAll(RegExp(r'\D'), '');
  return n.length == 8 ? '${n.substring(0, 5)}-${n.substring(5)}' : cep;
}

/// Retorna true se salvou.
Future<bool> abrirFormulario(
  BuildContext context, {
  required String titulo,
  required List<Campo> campos,
  required Future<void> Function(Map<String, String?> valores) salvar,
}) async {
  final salvou = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _FormDialog(titulo, campos, salvar),
  );
  return salvou ?? false;
}

class _FormDialog extends StatefulWidget {
  final String titulo;
  final List<Campo> campos;
  final Future<void> Function(Map<String, String?>) salvar;

  const _FormDialog(this.titulo, this.campos, this.salvar);

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    for (final c in widget.campos)
      c.chave: TextEditingController(
        text: c.chave == 'cep'
            ? c.inicial?.replaceAll(RegExp(r'\D'), '')
            : c.inicial,
      ),
  };
  Map _errosApi = {};
  String? _erro;
  bool _salvando = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() {
      _errosApi = {};
      _erro = null;
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await widget.salvar({
        for (final e in _controllers.entries)
          e.key: widget.campos.any((c) => c.chave == e.key && c.senha)
              ? e.value.text
              : e.value.text.trim().isEmpty
              ? null
              : e.value.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final dados = e is DioException ? e.response?.data : null;
      setState(() {
        _salvando = false;
        _erro = mensagemErro(e);
        if (dados is Map && dados['fieldErrors'] is Map) {
          _errosApi = dados['fieldErrors'] as Map;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in widget.campos)
                  if (c.opcoes != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue:
                            c.opcoes!.containsKey(c.inicial) ? c.inicial : null,
                        decoration: InputDecoration(
                          labelText: c.obrigatorio ? '${c.rotulo} *' : c.rotulo,
                          errorText: _errosApi[c.chave]?.toString(),
                        ),
                        items: [
                          for (final o in c.opcoes!.entries)
                            DropdownMenuItem(value: o.key, child: Text(o.value)),
                        ],
                        onChanged: (v) => _controllers[c.chave]!.text = v ?? '',
                        validator: (v) =>
                            v == null ? 'Campo obrigatório' : null,
                      ),
                    )
                  else if (c.simNao)
                    SwitchListTile(
                      title: Text(c.rotulo),
                      value: _controllers[c.chave]!.text == 'true',
                      onChanged: (v) => setState(
                        () => _controllers[c.chave]!.text = '$v',
                      ),
                    )
                  else
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextFormField(
                      controller: _controllers[c.chave],
                      maxLength: c.max,
                      obscureText: c.senha,
                      keyboardType: c.chave == 'cep'
                          ? TextInputType.number
                          : null,
                      inputFormatters: c.chave == 'cep'
                          ? [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(8),
                            ]
                          : null,
                      decoration: InputDecoration(
                        labelText: c.obrigatorio ? '${c.rotulo} *' : c.rotulo,
                        errorText: _errosApi[c.chave]?.toString(),
                        errorMaxLines: 3,
                        counterText: '',
                      ),
                      validator: (v) {
                        final texto = v?.trim() ?? '';
                        if (c.obrigatorio && texto.isEmpty) {
                          return 'Campo obrigatório';
                        }
                        if (c.chave == 'cep' && texto.length != 8) {
                          return 'Informe os 8 números';
                        }
                        if (c.senha && (v ?? '').length < 8) {
                          return 'Use pelo menos 8 caracteres';
                        }
                        return c.validar?.call(texto);
                      },
                    ),
                  ),
                if (_erro != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _erro!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _salvando ? null : _enviar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
