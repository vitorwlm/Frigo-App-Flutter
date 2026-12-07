// * ECRÃ DEFINIÇÕES (ecrã 14 do Figma). Abre pela roda dentada do Início
// * (ou pela regra de aviso nos Avisos).
// * Secções: Avisos (dias de antecedência, resumo diário) → Frigorífico
// * (temperatura-alvo, Câmara → Ligar ao frigorífico) → Demonstração (simular
// * estados, alimentos de exemplo) → Conta (Administração só para o admin,
// * Terminar sessão → volta ao Login).
import 'package:flutter/material.dart';

import '../data/frigorifico.dart';
import '../services/notificacoes.dart' as avisos;
import '../theme/app_spacing.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/list_card.dart';
import '../widgets/item_row.dart';
import '../widgets/screen_header.dart';
import '../widgets/section_title.dart';
import '../widgets/snack.dart';
import '../widgets/tag_chip.dart';
import 'admin.dart';
import 'onboarding.dart';

// ? texto de cada estado para os chips da Demonstração; switch para o
// ? compilador avisar se aparecer um estado novo
String _nomeEstado(EstadoFrigu e) {
  switch (e) {
    case EstadoFrigu.ok:
      return 'Tudo bem';
    case EstadoFrigu.temperaturaAlta:
      return 'Temperatura alta';
    case EstadoFrigu.semLigacao:
      return 'Sem ligação';
    case EstadoFrigu.portaAberta:
      return 'Porta aberta';
    case EstadoFrigu.porLigar:
      return 'Por ligar';
  }
}

// ? StatelessWidget: as definições estão no frigorifico (o Início e os
// ? Avisos usam os mesmos valores)
class Definicoes extends StatelessWidget {
  const Definicoes({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const seta = Icon(Icons.chevron_right, color: AppTokens.textPrimary);

    return Scaffold(
      body: SafeArea(
        // ? redesenha quando uma definição muda
        child: ListenableBuilder(
          listenable: frigorifico,
          builder: (context, _) {
            final int dias = frigorifico.diasAviso;

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.midsmall,
                AppSpacing.midsmall,
                AppSpacing.midsmall,
                AppSpacing.mid,
              ),
              children: [
                const ScreenHeader(
                  subtitulo: 'Frigu',
                  titulo: 'Definições',
                  voltar: true,
                ),
                const SizedBox(height: AppSpacing.midsmall),

                // * ---- Avisos ----
                const SectionTitle(titulo: 'Avisos'),
                const SizedBox(height: AppSpacing.midsmall),
                ListCard(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.midsmall),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Avisar-me com antecedência de',
                            style: textTheme.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.small),
                          // ? SegmentedButton porque são só 3 opções e vê-se
                          // ? logo qual está escolhida.
                          SegmentedButton<int>(
                            showSelectedIcon: false,
                            // ? ocupa a largura toda
                            expandedInsets: EdgeInsets.zero,
                            segments: const [
                              ButtonSegment(value: 1, label: Text('1 dia')),
                              ButtonSegment(value: 2, label: Text('2 dias')),
                              ButtonSegment(value: 3, label: Text('3 dias')),
                            ],
                            selected: {dias},
                            onSelectionChanged: (s) =>
                                frigorifico.mudarDiasAviso(s.first),
                          ),
                        ],
                      ),
                    ),
                    ItemRow(
                      titulo: 'Resumo diário às $horaResumo',
                      detalhe: dias == 1
                          ? 'O que expira amanhã e uma receita'
                          : 'O que expira nos próximos $dias dias e uma receita',
                      trailing: Switch(
                        value: frigorifico.resumoDiario,
                        onChanged: frigorifico.mudarResumoDiario,
                      ),
                      // ? tocar na linha também liga/desliga (alvo maior que
                      // ? o Switch sozinho)
                      onTap: () => frigorifico.mudarResumoDiario(
                        !frigorifico.resumoDiario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.midsmall),

                // * ---- Frigorífico ----
                const SectionTitle(titulo: 'Frigorífico'),
                const SizedBox(height: AppSpacing.midsmall),
                ListCard(
                  children: [
                    ItemRow(
                      titulo: 'Temperatura-alvo',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TagChip(
                            texto:
                                '${numeroPt(frigorifico.alvoMin)}–${numeroPt(frigorifico.alvoMax)} °C',
                          ),
                          const SizedBox(width: AppSpacing.small),
                          seta,
                        ],
                      ),
                      onTap: () => _mudarTemperatura(context),
                    ),
                    ItemRow(
                      titulo: 'Câmara',
                      detalhe: 'Tira uma foto quando a porta fecha',
                      trailing: seta,
                      // ? reabre o passo do Wi-Fi do onboarding, em vez de
                      // ? ter um 2.º ecrã igual
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const LigarFrigorifico(dasDefinicoes: true),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.midsmall),

                // * ---- Demonstração ----
                // * muda os sensores falsos para ver os estados do Início:
                // * serve para testar e para a apresentação sem a placa ligada
                const SectionTitle(titulo: 'Demonstração'),
                const SizedBox(height: AppSpacing.midsmall),
                ListCard(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.midsmall),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Estado do frigorífico',
                            style: textTheme.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.small),
                          if (frigorifico.temLeiturasReais)
                            Text(
                              'Há leituras da placa: o estado volta ao real '
                              'na próxima leitura.',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppTokens.textSecondary,
                              ),
                            ),
                          Wrap(
                            spacing: AppSpacing.small,
                            runSpacing: AppSpacing.small,
                            children: [
                              // ? "Por ligar" só aparece quando a placa ainda
                              // ? não mandou leituras (é o estado real nesse
                              // ? caso); com leituras não faz sentido
                              for (final e in EstadoFrigu.values)
                                if (e != EstadoFrigu.porLigar ||
                                    (frigorifico.naNuvem &&
                                        !frigorifico.temLeiturasReais))
                                  ChoiceChip(
                                  label: Text(_nomeEstado(e)),
                                  selected: frigorifico.estado == e,
                                  onSelected: (_) => frigorifico.simular(e),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // ? para a apresentação: mostra logo uma notificação
                    // ? sem esperar pelas 18h nem por um alimento a acabar
                    ItemRow(
                      titulo: 'Testar notificação',
                      detalhe: 'Mostra um aviso agora no telemóvel',
                      trailing: seta,
                      onTap: () => avisos.avisarAgora(
                        9,
                        'Frigu',
                        'As notificações estão a funcionar.',
                      ),
                    ),
                    // ! só o admin: mexem nos dados de todas as contas (e o
                    // ! Supabase confirma outra vez dentro das funções SQL)
                    if (frigorifico.eAdmin) ...[
                      ItemRow(
                        titulo: 'Pôr dados falsos',
                        detalhe:
                            'Alimentos, Impacto, compras e 7 dias de '
                            'temperatura no Supabase',
                        trailing: seta,
                        onTap: () async {
                          final msg = await frigorifico.porDadosFalsos();
                          if (context.mounted) mostrarMensagem(context, msg);
                        },
                      ),
                      ItemRow(
                        titulo: 'Apagar todos os dados',
                        detalhe:
                            'Ficam só as contas, as receitas e as validades',
                        corTitulo: AppTokens.textDanger,
                        onTap: () => _apagarDados(context),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.midsmall),

                // * ---- Conta ----
                const SectionTitle(titulo: 'Conta'),
                const SizedBox(height: AppSpacing.midsmall),
                ListCard(
                  children: [
                    ItemRow(
                      titulo: frigorifico.nomeUtilizador,
                      detalhe: frigorifico.email,
                      trailing: TagChip(
                        texto: frigorifico.eAdmin
                            ? 'Administrador'
                            : 'Utilizador',
                        tom: frigorifico.eAdmin ? TagTom.marca : TagTom.neutro,
                      ),
                    ),
                    // ! só o admin vê a Administração (e mesmo que alguém lá
                    // ! chegasse, o RLS do Supabase não o deixava escrever)
                    if (frigorifico.eAdmin)
                      ItemRow(
                        titulo: 'Administração',
                        detalhe: 'Receitas e validades por categoria',
                        trailing: seta,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Admin(),
                          ),
                        ),
                      ),
                    ItemRow(
                      titulo: 'Terminar sessão',
                      corTitulo: AppTokens.textDanger,
                      onTap: () => _terminarSessao(context),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ? Folha com um RangeSlider para escolher o mínimo e o máximo (um só
  // ? slider com 2 pontas, em vez de 2 campos de texto)
  void _mudarTemperatura(BuildContext context) {
    RangeValues valores = RangeValues(frigorifico.alvoMin, frigorifico.alvoMax);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        // ? StatefulBuilder: setState só para esta folha
        return StatefulBuilder(
          builder: (context, setFolha) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.midsmall,
              0,
              AppSpacing.midsmall,
              AppSpacing.mid,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Temperatura-alvo', style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.small),
                Text(
                  '${numeroPt(valores.start)}-${numeroPt(valores.end)} °C',
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppTokens.textBrand,
                  ),
                ),
                RangeSlider(
                  values: valores,
                  min: 0,
                  max: 8,
                  // ? 0 a 8 °C em passos de 0,5 °C (16 divisões)
                  divisions: 16,
                  onChanged: (v) {
                    // ? pelo menos 1 °C entre o mínimo e o máximo, igual à
                    // ? histerese de ±1 °C do termóstato da placa
                    if (v.end - v.start >= 1) setFolha(() => valores = v);
                  },
                ),
                Text(
                  'Acima do máximo durante 5 min, a app avisa-te.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTokens.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.midsmall),
                AppButton(
                  texto: 'Guardar',
                  expandir: true,
                  onPressed: () async {
                    // ? guarda o messenger antes de fechar a folha: depois do
                    // ? pop o context da folha já não serve para a snackbar
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(context);
                    final erro = await frigorifico.mudarAlvo(
                      valores.start,
                      valores.end,
                    );
                    if (erro != null) {
                      messenger.showSnackBar(SnackBar(content: Text(erro)));
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ? Apagar não se desfaz: pergunta primeiro e diz o que vai e o que fica
  Future<void> _apagarDados(BuildContext context) async {
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar todos os dados?'),
        content: const Text(
          'Apaga do Supabase os alimentos, o histórico do Impacto, a lista '
          'de compras, as fotos, as leituras e as aberturas da porta, para '
          'todas as contas.\n\nFicam as contas, as receitas e as validades. '
          'Não dá para desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Apagar',
              style: TextStyle(color: AppTokens.textDanger),
            ),
          ),
        ],
      ),
    );
    if (sim != true) return;
    final msg = await frigorifico.apagarDados();
    if (context.mounted) mostrarMensagem(context, msg);
  }

  Future<void> _terminarSessao(BuildContext context) async {
    // ? pergunta primeiro porque sair obriga a voltar a escrever a
    // ? palavra-passe; showDialog devolve o valor passado ao Navigator.pop
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terminar sessão?'),
        content: const Text('Tens de voltar a entrar para ver o frigorífico.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Terminar sessão',
              style: TextStyle(color: AppTokens.textDanger),
            ),
          ),
        ],
      ),
    );
    // ! mounted = o ecrã ainda existe depois do await
    if (sim == true && context.mounted) {
      // ? fecha os ecrãs por cima: o _PortaoLogin do main.dart mostra o Login
      // ? sozinho quando a sessão acaba
      Navigator.popUntil(context, (rota) => rota.isFirst);
      await frigorifico.sair();
    }
  }
}
