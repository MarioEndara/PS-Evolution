import 'package:flutter/material.dart';
import '../../domain/models/categoria.dart';
import '../../domain/models/plataforma.dart';
import '../../domain/models/producto.dart';
import 'package:go_router/go_router.dart';

class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback? onTap;

  const ProductoCard({super.key, required this.producto, this.onTap});

  @override
  Widget build(BuildContext context) {
    final stockBajo = producto.stock < producto.categoria.umbralStockBajo;

    return Card(
      child: InkWell(
        onTap: onTap ?? () => context.push('/inventario/${producto.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5C07B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconoCategoria(producto.categoria),
                  color: const Color(0xFFE5C07B),
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${producto.plataforma.nombre} · ${producto.categoria.nombre}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${producto.precioVenta.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Color(0xFF20C997),
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: stockBajo
                          ? Colors.red.withValues(alpha: 0.2)
                          : Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Stock: ${producto.stock}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: stockBajo
                            ? Colors.red
                            : const Color(0xFF20C997),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Icon(Icons.chevron_right, color: Colors.white54),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconoCategoria(Categoria c) {
    switch (c) {
      case Categoria.consola:
        return Icons.videogame_asset;
      case Categoria.mando:
        return Icons.sports_esports;
      case Categoria.accesorio:
        return Icons.cable;
    }
  }
}