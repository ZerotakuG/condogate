import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  // ─── Sesión actual ──────────────────────────────────────────

  Future<Usuario?> getUsuarioActual() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _getUsuarioPorUid(firebaseUser.uid);
  }

  Future<Usuario?> _getUsuarioPorUid(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    if (!doc.exists) return null;
    return Usuario.fromMap({...doc.data()!, 'id': doc.id});
  }

  // ─── Login ──────────────────────────────────────────────────

  Future<Usuario?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _getUsuarioPorUid(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _mensajeError(e.code);
    }
  }

  // ─── Crear usuario (solo admin) ─────────────────────────────

  Future<Usuario> crearUsuario({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    required Rol rol,
    String? residenteId,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final usuario = Usuario(
        id: cred.user!.uid,
        nombre: nombre,
        apellido: apellido,
        email: email,
        password: '',
        rol: rol,
        residenteId: residenteId,
      );
      await _db
          .collection('usuarios')
          .doc(cred.user!.uid)
          .set(usuario.toMap());
      return usuario;
    } on FirebaseAuthException catch (e) {
      throw _mensajeError(e.code);
    }
  }

  // ─── Reset de contraseña ────────────────────────────────────

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _mensajeError(e.code);
    }
  }

  // ─── Listar usuarios ────────────────────────────────────────

  Future<List<Usuario>> getUsuarios() async {
    final snap = await _db.collection('usuarios').get();
    return snap.docs
        .map((d) => Usuario.fromMap({...d.data(), 'id': d.id}))
        .toList();
  }

  // ─── Eliminar usuario ───────────────────────────────────────

  Future<void> eliminarUsuario(String uid) async {
    await _db.collection('usuarios').doc(uid).delete();
  }

  // ─── Cerrar sesión ──────────────────────────────────────────────────

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  // ─── Mensajes de error amigables ────────────────────────────

  String _mensajeError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe una cuenta con ese correo';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres';
      case 'invalid-email':
        return 'El correo no es válido';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      default:
        return 'Error de autenticación. Intenta de nuevo';
    }
  }
}
