// * Escala de espaçamentos da FOUNDATIONS (space/* no Figma). Uso estes nomes
// * em vez de números soltos nos ecrãs para os espaços serem sempre os do Figma
class AppSpacing {
  // ? 4 e 12 ficam fora da escala de 8 em 8, mas o Figma usa-os (ícone +
  // ? texto, margem vertical dos botões): space/xsmall e space/smallmid
  static const double xsmall = 4;
  static const double small = 8;
  static const double smallmid = 12;
  static const double midsmall = 16;
  static const double mid = 24;
  static const double midlarge = 32;
  static const double large = 48;
}

// ? Raios dos cantos (radius/* no Figma); full = 999 dá uma pílula perfeita
class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;
}
