enum Plataforma {
  ps3,
  ps4,
  ps5,
  xboxSeriesS,
  xboxSeriesX,
  switchOled,
  psVita,
  otra,
}

extension PlataformaExtension on Plataforma {
  String get nombre {
    switch (this) {
      case Plataforma.ps3: return 'PS3';
      case Plataforma.ps4: return 'PS4';
      case Plataforma.ps5: return 'PS5';
      case Plataforma.xboxSeriesS: return 'Xbox Series S';
      case Plataforma.xboxSeriesX: return 'Xbox Series X';
      case Plataforma.switchOled: return 'Switch OLED';
      case Plataforma.psVita: return 'PS Vita';
      case Plataforma.otra: return 'Otra';
    }
  }
}