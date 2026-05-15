import 'package:flutter/material.dart';
import '../../utils/utilsEstadisticas/UtilsEstadisticas.dart';

class TarjetaTotalReportes {
  Future<int> _obtenerTotalReportes() async {
    final utils = Utilsestadisticas();
    await utils.cargarReportes();
    return utils.obtenerTotalReportes();
  }

  Widget tarjetaTotalReportes() {
    return FutureBuilder<int>(
      future: _obtenerTotalReportes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _contenedorBase(
            child: const SizedBox(
              height: 78,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError) {
          return _contenedorBase(
            child: const SizedBox(
              height: 78,
              child: Center(
                child: Text(
                  'Error al cargar total',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }

        final total = snapshot.data ?? 0;

        return _contenedorBase(
          child: Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF1FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  color: Color(0xFF2F73F6),
                  size: 34,
                ),
              ),

              const SizedBox(width: 18),

              const Expanded(
                child: Text(
                  'reportados en la\nuniversidad',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                    height: 1.25,
                  ),
                ),
              ),

              Text(
                total.toString(),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _contenedorBase({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
