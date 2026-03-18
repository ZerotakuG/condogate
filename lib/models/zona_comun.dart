import 'dart:convert';

class ZonaComun {
  final String id;
  String nombre;
  String descripcion;
  int capacidad;
  List<String> horarios; // ej: ["08:00", "10:00", "14:00"]
  bool activa;

  ZonaComun({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.capacidad,
    required this.horarios,
    this.activa = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nombre': nombre,
        'descripcion': descripcion,
        'capacidad': capacidad,
        'horarios': horarios,
        'activa': activa,
      };

  factory ZonaComun.fromMap(Map<String, dynamic> map) => ZonaComun(
        id: map['id'],
        nombre: map['nombre'],
        descripcion: map['descripcion'],
        capacidad: map['capacidad'],
        horarios: List<String>.from(map['horarios']),
        activa: map['activa'] ?? true,
      );
}

class Reserva {
  final String id;
  final String zonaId;
  final String zonaNombre;
  final String residenteId;
  final String residenteNombre;
  final String apartamento;
  final DateTime fecha;
  final String horario;
  EstadoReserva estado;

  Reserva({
    required this.id,
    required this.zonaId,
    required this.zonaNombre,
    required this.residenteId,
    required this.residenteNombre,
    required this.apartamento,
    required this.fecha,
    required this.horario,
    this.estado = EstadoReserva.pendiente,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'zonaId': zonaId,
        'zonaNombre': zonaNombre,
        'residenteId': residenteId,
        'residenteNombre': residenteNombre,
        'apartamento': apartamento,
        'fecha': fecha.toIso8601String(),
        'horario': horario,
        'estado': estado.index,
      };

  factory Reserva.fromMap(Map<String, dynamic> map) => Reserva(
        id: map['id'],
        zonaId: map['zonaId'],
        zonaNombre: map['zonaNombre'],
        residenteId: map['residenteId'],
        residenteNombre: map['residenteNombre'],
        apartamento: map['apartamento'],
        fecha: DateTime.parse(map['fecha']),
        horario: map['horario'],
        estado: EstadoReserva.values[map['estado']],
      );
}

enum EstadoReserva { pendiente, aprobada, rechazada, cancelada }

extension EstadoReservaExt on EstadoReserva {
  String get label {
    switch (this) {
      case EstadoReserva.pendiente:
        return 'Pendiente';
      case EstadoReserva.aprobada:
        return 'Aprobada';
      case EstadoReserva.rechazada:
        return 'Rechazada';
      case EstadoReserva.cancelada:
        return 'Cancelada';
    }
  }
}
