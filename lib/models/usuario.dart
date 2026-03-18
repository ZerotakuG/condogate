import 'dart:convert';

enum Rol { celador, administrador, residente }

extension RolExt on Rol {
  String get label {
    switch (this) {
      case Rol.celador: return 'Celador';
      case Rol.administrador: return 'Administrador';
      case Rol.residente: return 'Residente';
    }
  }

  String get emoji {
    switch (this) {
      case Rol.celador: return '👮';
      case Rol.administrador: return '👔';
      case Rol.residente: return '🏠';
    }
  }
}

class Usuario {
  final String id;
  final String nombre;
  final String apellido;
  final String email;
  final String password; // solo usado localmente, nunca en Firestore
  final Rol rol;
  final String? residenteId;

  Usuario({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    this.password = '',
    required this.rol,
    this.residenteId,
  });

  String get nombreCompleto => '$nombre $apellido';

  String get iniciales {
    final n = nombre.isNotEmpty ? nombre[0].toUpperCase() : '';
    final a = apellido.isNotEmpty ? apellido[0].toUpperCase() : '';
    return '$n$a';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'rol': rol.index,
        'residenteId': residenteId,
      };

  factory Usuario.fromMap(Map<String, dynamic> map) => Usuario(
        id: map['id'] ?? '',
        nombre: map['nombre'] ?? '',
        apellido: map['apellido'] ?? '',
        email: map['email'] ?? '',
        rol: Rol.values[map['rol'] ?? 0],
        residenteId: map['residenteId'],
      );

  String toJson() => json.encode(toMap());
  factory Usuario.fromJson(String source) =>
      Usuario.fromMap(json.decode(source));
}
