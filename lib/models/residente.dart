import 'dart:convert';

class Residente {
  final String id;
  String nombre;
  String apellido;
  String apartamento;
  String telefono;
  String telefonoAlt;
  String email;
  List<String> personas; // personas que viven con él
  List<String> vehiculos;
  String notas;
  DateTime fechaIngreso;
  bool activo;

  Residente({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.apartamento,
    required this.telefono,
    this.telefonoAlt = '',
    this.email = '',
    this.personas = const [],
    this.vehiculos = const [],
    this.notas = '',
    required this.fechaIngreso,
    this.activo = true,
  });

  String get nombreCompleto => '$nombre $apellido';

  String get iniciales {
    final n = nombre.isNotEmpty ? nombre[0].toUpperCase() : '';
    final a = apellido.isNotEmpty ? apellido[0].toUpperCase() : '';
    return '$n$a';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'apartamento': apartamento,
      'telefono': telefono,
      'telefonoAlt': telefonoAlt,
      'email': email,
      'personas': personas,
      'vehiculos': vehiculos,
      'notas': notas,
      'fechaIngreso': fechaIngreso.toIso8601String(),
      'activo': activo,
    };
  }

  factory Residente.fromMap(Map<String, dynamic> map) {
    return Residente(
      id: map['id'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      apartamento: map['apartamento'],
      telefono: map['telefono'],
      telefonoAlt: map['telefonoAlt'] ?? '',
      email: map['email'] ?? '',
      personas: List<String>.from(map['personas'] ?? []),
      vehiculos: List<String>.from(map['vehiculos'] ?? []),
      notas: map['notas'] ?? '',
      fechaIngreso: DateTime.parse(map['fechaIngreso']),
      activo: map['activo'] ?? true,
    );
  }

  String toJson() => json.encode(toMap());
  factory Residente.fromJson(String source) =>
      Residente.fromMap(json.decode(source));
}
