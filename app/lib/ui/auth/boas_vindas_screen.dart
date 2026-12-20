import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/services/sessao_storage.dart';
import '../core/tema/cores.dart';
import '../core/tema/tema_claro.dart';

class BoasVindasScreen extends StatelessWidget {
  const BoasVindasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final aviso = context.watch<SessaoStorage>().aviso;

    final temaCartao = temaClaro();

    return Scaffold(
      backgroundColor: cores.navy,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Theme(
                      data: temaCartao,
                      child: Card(
                        margin: EdgeInsets.zero,
                        color: temaCartao.cardColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Image.asset(
                                    'assets/brand/rumo-app-color-full-new.png',
                                    width: 180,
                                    semanticLabel: 'Rumo',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Anote entradas e saídas, separe por carteira e veja o saldo na hora.',
                                textAlign: TextAlign.center,
                                style: temaCartao.textTheme.bodyMedium
                                    ?.copyWith(
                                      color: temaCartao
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 24),
                              if (aviso != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    aviso,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: temaCartao.colorScheme.error,
                                    ),
                                  ),
                                ),
                              FilledButton(
                                onPressed: () => context.go('/cadastro'),
                                child: const Text('Criar conta'),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => context.go('/login'),
                                child: const Text('Já tenho conta'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
