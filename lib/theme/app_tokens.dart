import 'package:flutter/material.dart';

import 'app_colors.dart';

// * Cores com significado (coleção "tokens" do Figma).
// * Os ecrãs usam estas; a paleta (AppColors) só se usa aqui. Assim um ecrã
// * diz "textDanger" e não "danger600": se o tom mudar, muda só aqui.
class AppTokens {
  // ? fundos
  static const Color bgApp = AppColors.gray100;
  static const Color bgSurface = AppColors.white;
  static const Color bgSubtle = AppColors.gray100;
  static const Color bgTrack = AppColors.gray200;
  static const Color bgTonal = AppColors.primary200;
  static const Color bgTonalSoft = AppColors.primary100;
  static const Color bgDanger = AppColors.danger100;
  static const Color bgWarning = AppColors.warning100;

  // ? cartões hero (o grande cartão de cima do Início), uma cor por estado
  // ? do frigorífico: ok, temperatura alta, porta aberta, sem ligação
  static const Color heroOk = AppColors.primary600;
  static const Color heroDanger = AppColors.danger600;
  static const Color heroWarning = AppColors.warning700;
  static const Color heroOffline = AppColors.gray600;
  static const Color heroOverlay = AppColors.white16;
  static const Color heroBorder = AppColors.white24;

  // ? texto
  static const Color textPrimary = AppColors.gray900;
  static const Color textSecondary = AppColors.gray500;
  static const Color textOnHero = AppColors.white;
  static const Color textBrand = AppColors.primary700;
  static const Color textDanger = AppColors.danger600;
  static const Color textWarning = AppColors.warning700;

  // ? contornos
  static const Color border = AppColors.gray200;
  static const Color borderStrong = AppColors.gray400;
  // ? border/control no Figma: contorno de campos, círculos de marcar e
  // ? botões com contorno. 3,96:1 em branco (WCAG 1.4.11 pede 3:1); o
  // ? border (gray200) fica só para cartões e divisórias, que são decoração
  static const Color borderControl = AppColors.gray400;

  // ? barra de cor das linhas do inventário (urgente, aviso, normal)
  static const Color statusDanger = AppColors.danger500;
  static const Color statusWarning = AppColors.warning500;
  static const Color statusNeutral = AppColors.gray400;
  static const Color statusBrand = AppColors.primary500;
}
