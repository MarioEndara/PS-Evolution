enum Categoria {
  consola,
  mando,
  accesorio,
}

extension CategoriaExtension on Categoria {
  String get nombre {
    switch (this) {
      case Categoria.consola: return 'Consola';
      case Categoria.mando: return 'Mando';
      case Categoria.accesorio: return 'Accesorio';
    }
  }

  int get umbralStockBajo {
    switch (this) {
      case Categoria.consola: return 2;
      case Categoria.mando: return 3;
      case Categoria.accesorio: return 5;
    }
  }
}