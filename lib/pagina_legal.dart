import 'package:flutter/material.dart';
import 'textos_legais.dart';

/// a tela que mostra a Política de Privacidade ou os Termos de Uso.
class PaginaLegal extends StatelessWidget {
  const PaginaLegal({super.key, required this.documento});

  final DocumentoLegal documento;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(documento.titulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              documento.atualizado,
              style: textos.bodySmall?.copyWith(color: cores.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            for (final secao in documento.secoes) ...[
              Text(secao.titulo, style: textos.titleMedium),
              const SizedBox(height: 6),
              SelectableText(secao.corpo, style: textos.bodyMedium),
              const SizedBox(height: 22),
            ],
          ],
        ),
      ),
    );
  }
}