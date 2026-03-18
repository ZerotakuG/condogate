import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../models/residente.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class ResidenteDetalleScreen extends StatelessWidget {
  final Residente residente;
  const ResidenteDetalleScreen({super.key, required this.residente});

  Future<void> _llamar(String telefono) async {
    final uri = Uri.parse('tel:$telefono');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Perfil del residente')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: Column(
              children: [
                AvatarCircle(iniciales: residente.iniciales, size: 64),
                const SizedBox(height: 12),
                Text(
                  residente.nombreCompleto,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Apartamento ${residente.apartamento}',
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
                // Botones de llamada
                Row(
                  children: [
                    Expanded(
                      child: _CallButton(
                        label: residente.telefono,
                        icon: Icons.phone,
                        color: AppTheme.teal,
                        onTap: () => _llamar(residente.telefono),
                      ),
                    ),
                    if (residente.telefonoAlt.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CallButton(
                          label: residente.telefonoAlt,
                          icon: Icons.phone_outlined,
                          color: AppTheme.primary,
                          onTap: () => _llamar(residente.telefonoAlt),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Datos de contacto
          if (residente.email.isNotEmpty)
            _InfoCard(
              titulo: 'Correo electrónico',
              icon: Icons.email_outlined,
              valor: residente.email,
            ),
          const SizedBox(height: 8),
          // Personas
          if (residente.personas.isNotEmpty)
            _ListCard(
              titulo: 'Personas en el apartamento',
              icon: Icons.people_outline,
              items: residente.personas,
              color: AppTheme.primary,
            ),
          const SizedBox(height: 8),
          // Vehículos
          if (residente.vehiculos.isNotEmpty)
            _ListCard(
              titulo: 'Vehículos',
              icon: Icons.directions_car_outlined,
              items: residente.vehiculos,
              color: AppTheme.amber,
            ),
          const SizedBox(height: 8),
          // Notas
          if (residente.notas.isNotEmpty)
            _InfoCard(
              titulo: 'Notas',
              icon: Icons.notes,
              valor: residente.notas,
            ),
          const SizedBox(height: 8),
          // Fecha ingreso
          _InfoCard(
            titulo: 'Fecha de ingreso',
            icon: Icons.calendar_today_outlined,
            valor: DateFormat('d \'de\' MMMM, yyyy', 'es').format(residente.fechaIngreso),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CallButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String titulo;
  final IconData icon;
  final String valor;

  const _InfoCard({required this.titulo, required this.icon, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(valor, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final String titulo;
  final IconData icon;
  final List<String> items;
  final Color color;

  const _ListCard({required this.titulo, required this.icon, required this.items, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(titulo, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(item, style: const TextStyle(fontSize: 14))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
