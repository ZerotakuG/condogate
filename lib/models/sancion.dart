import 'dart:convert';

enum TipoSancion { multa, llamadoAtencion, aviso }

extension TipoSancionExt on TipoSancion {
  String get label {
    switch (this) {
      case TipoSancion.multa:
        return 'Multa';
      case TipoSancion.llamadoAtencion:
        return 'Llamado de atención';
      case TipoSancion.aviso:
        return 'Aviso preventivo';
    }
  }
}

enum EstadoSancion { pendiente, pagada, apelada, anulada }

extension EstadoSancionExt on EstadoSancion {
  String get label {
    switch (this) {
      case EstadoSancion.pendiente:
        return 'Pendiente';
      case EstadoSancion.pagada:
        return 'Pagada';
      case EstadoSancion.apelada:
        return 'Apelada';
      case EstadoSancion.anulada:
        return 'Anulada';
    }
  }
}

class Sancion {
  final String id;
  final String residenteId;
  final String residenteNombre;
  final String apartamento;
  TipoSancion tipo;
  EstadoSancion estado;
  String descripcion;
  double? monto;
  DateTime fecha;
  String creadoPor;

  Sancion({
    required this.id,
    required this.residenteId,
    required this.residenteNombre,
    required this.apartamento,
    required this.tipo,
    this.estado = EstadoSancion.pendiente,
    required this.descripcion,
    this.monto,
    required this.fecha,
    required this.creadoPor,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'residenteId': residenteId,
      'residenteNombre': residenteNombre,
      'apartamento': apartamento,
      'tipo': tipo.index,
      'estado': estado.index,
      'descripcion': descripcion,
      'monto': monto,
      'fecha': fecha.toIso8601String(),
      'creadoPor': creadoPor,
    };
  }

  factory Sancion.fromMap(Map<String, dynamic> map) {
    return Sancion(
      id: map['id'],
      residenteId: map['residenteId'],
      residenteNombre: map['residenteNombre'],
      apartamento: map['apartamento'],
      tipo: TipoSancion.values[map['tipo']],
      estado: EstadoSancion.values[map['estado']],
      descripcion: map['descripcion'],
      monto: map['monto']?.toDouble(),
      fecha: DateTime.parse(map['fecha']),
      creadoPor: map['creadoPor'],
    );
  }

  String toJson() => json.encode(toMap());
  factory Sancion.fromJson(String source) =>
      Sancion.fromMap(json.decode(source));
}
