import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_tokens.dart';

// * Botão do sistema de design (componente Botão do Figma). Uso este em vez
// * de FilledButton/TextButton soltos para todos os botões terem as mesmas
// * cores e tamanhos. Usado em quase todos os ecrãs.

// ? as variantes "type" e os 3 conjuntos do Figma (Botão · principal, perigo, neutro);
// ? dois enums porque tipo e cor combinam-se (ex.: stroke + danger)
enum BotaoTipo { fill, tonal, ghost, stroke }

enum BotaoCor { primary, danger, neutral }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.texto,
    required this.onPressed,
    this.tipo = BotaoTipo.fill,
    this.cor = BotaoCor.primary,
    this.icone,
    this.expandir = false,
  });

  final String texto;
  // ? null = botão desativado (o Flutter pinta-o a cinzento sozinho)
  final VoidCallback? onPressed;
  final BotaoTipo tipo;
  final BotaoCor cor;
  final IconData? icone;
  // ? true = ocupa a largura toda
  final bool expandir;

  @override
  Widget build(BuildContext context) {
    // ? conteúdo igual para todos: ícone opcional + texto
    final Widget conteudo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icone != null) ...[
          Icon(icone, size: 20),
          const SizedBox(width: AppSpacing.small),
        ],
        // ? Flexible + reticências: num ecrã estreito o texto corta em vez
        // ? de sair do botão
        Flexible(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    // ? cada tipo usa o botão do Material que já tem esse aspeto; aqui só
    // ? mudam as cores (a forma e a altura vêm do app_theme.dart)
    Widget botao;
    switch (tipo) {
      case BotaoTipo.fill:
        Color fundo = AppColors.primary500;
        Color frente = AppColors.white;
        // ? contorno só no neutral: o fundo branco precisa dele para se ver
        // ? que é um botão fora de um cartão (Figma: neutral fill)
        BorderSide? contorno;
        if (cor == BotaoCor.danger) {
          // ? danger600 e não 500: o branco sobre o 500 não chega ao contraste
          // ? mínimo de acessibilidade
          fundo = AppColors.danger600;
        } else if (cor == BotaoCor.neutral) {
          // ? branco e não gray100: o gray100 é a cor do fundo da app e o
          // ? botão desaparecia (contraste 1:1)
          fundo = AppTokens.bgSurface;
          frente = AppColors.gray900;
          contorno = const BorderSide(color: AppTokens.borderControl, width: 1.5);
        }
        botao = FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: fundo,
            foregroundColor: frente,
            side: contorno,
          ),
          child: conteudo,
        );
      case BotaoTipo.tonal:
        // ? cores iguais às do Figma (Botão · perigo/neutro, type=tonal)
        Color fundo = AppColors.primary200;
        Color frente = AppColors.primary700;
        if (cor == BotaoCor.danger) {
          fundo = AppColors.danger100;
          frente = AppColors.danger700;
        } else if (cor == BotaoCor.neutral) {
          fundo = AppColors.gray700;
          frente = AppColors.white;
        }
        botao = FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: fundo,
            foregroundColor: frente,
            // ? 24 dos lados, igual ao Figma (antes 16)
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.mid),
          ),
          child: conteudo,
        );
      case BotaoTipo.ghost:
        Color frente = AppColors.primary500;
        if (cor == BotaoCor.danger) frente = AppColors.danger600;
        if (cor == BotaoCor.neutral) frente = AppColors.gray900;
        botao = TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(foregroundColor: frente),
          child: conteudo,
        );
      case BotaoTipo.stroke:
        Color frente = AppColors.primary500;
        Color borda = AppColors.primary500;
        if (cor == BotaoCor.danger) {
          frente = AppColors.danger600;
          borda = AppColors.danger500;
        } else if (cor == BotaoCor.neutral) {
          frente = AppColors.gray900;
          borda = AppColors.gray400;
        }
        botao = OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: frente,
            side: BorderSide(color: borda, width: 1.5),
          ),
          child: conteudo,
        );
    }

    // ? SizedBox com largura infinita = o botão ocupa a largura toda
    if (expandir) {
      return SizedBox(width: double.infinity, child: botao);
    }
    return botao;
  }
}
