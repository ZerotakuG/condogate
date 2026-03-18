import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/residente.dart';
import '../models/sancion.dart';
import '../models/zona_comun.dart';

class StorageService {
  final _db = FirebaseFirestore.instance;

  // ─── Residentes ───────────────────────────────────────────────

  Future<List<Residente>> getResidentes() async {
    final snap = await _db
        .collection('residentes')
        .where('activo', isEqualTo: true)
        .orderBy('apellido')
        .get();
    return snap.docs
        .map((d) => Residente.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Stream<List<Residente>> streamResidentes() {
    return _db
        .collection('residentes')
        .where('activo', isEqualTo: true)
        .orderBy('apellido')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Residente.fromMap({...d.data(), 'id': d.id}))
            .toList());
  }

  Future<void> agregarResidente(Residente r) async {
    await _db.collection('residentes').doc(r.id).set(r.toMap());
  }

  Future<void> editarResidente(Residente r) async {
    await _db.collection('residentes').doc(r.id).update(r.toMap());
  }

  Future<void> eliminarResidente(String id) async {
    await _db.collection('residentes').doc(id).update({'activo': false});
  }

  // ─── Sanciones ────────────────────────────────────────────────

  Future<List<Sancion>> getSanciones() async {
    final snap = await _db
        .collection('sanciones')
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs
        .map((d) => Sancion.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Stream<List<Sancion>> streamSanciones() {
    return _db
        .collection('sanciones')
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Sancion.fromMap({...d.data(), 'id': d.id}))
            .toList());
  }

  Future<List<Sancion>> getSancionesPorResidente(String residenteId) async {
    final snap = await _db
        .collection('sanciones')
        .where('residenteId', isEqualTo: residenteId)
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs
        .map((d) => Sancion.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<void> agregarSancion(Sancion s) async {
    await _db.collection('sanciones').doc(s.id).set(s.toMap());
  }

  Future<void> actualizarEstadoSancion(String id, EstadoSancion estado) async {
    await _db.collection('sanciones').doc(id).update({'estado': estado.index});
  }

  // ─── Zonas Comunes ────────────────────────────────────────────

  Future<List<ZonaComun>> getZonas() async {
    final snap = await _db
        .collection('zonas')
        .where('activa', isEqualTo: true)
        .get();
    if (snap.docs.isEmpty) {
      await _seedZonas();
      return getZonas();
    }
    return snap.docs
        .map((d) => ZonaComun.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<void> _seedZonas() async {
    final zonas = [
      ZonaComun(id: 'z1', nombre: 'Piscina',
          descripcion: 'Piscina principal del condominio',
          capacidad: 20, horarios: ['08:00', '10:00', '12:00', '14:00', '16:00']),
      ZonaComun(id: 'z2', nombre: 'Salón comunal',
          descripcion: 'Salón para eventos y reuniones',
          capacidad: 50, horarios: ['09:00', '13:00', '17:00']),
      ZonaComun(id: 'z3', nombre: 'Cancha de tenis',
          descripcion: 'Cancha de tenis y múltiple',
          capacidad: 4, horarios: ['07:00', '09:00', '11:00', '15:00', '17:00']),
    ];
    final batch = _db.batch();
    for (final z in zonas) {
      batch.set(_db.collection('zonas').doc(z.id), z.toMap());
    }
    await batch.commit();
  }

  // ─── Reservas ─────────────────────────────────────────────────

  Future<List<Reserva>> getReservas() async {
    final snap = await _db
        .collection('reservas')
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs
        .map((d) => Reserva.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<List<Reserva>> getReservasPorResidente(String residenteId) async {
    final snap = await _db
        .collection('reservas')
        .where('residenteId', isEqualTo: residenteId)
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs
        .map((d) => Reserva.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<void> agregarReserva(Reserva r) async {
    await _db.collection('reservas').doc(r.id).set(r.toMap());
  }

  Future<void> actualizarEstadoReserva(String id, EstadoReserva estado) async {
    await _db.collection('reservas').doc(id).update({'estado': estado.index});
  }
}
