import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/usuario.dart';
import '../models/residente.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  final _auth = AuthService();
  List<Usuario> _usuarios = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final lista = await _auth.getUsuarios();
    if (mounted) setState(() { _usuarios = lista; _loading = false; });
  }

  Future<void> _crearUsuario() async {
    final storage = StorageService();
    final residentes = await storage.getResidentes();
    if (!mounted) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UsuarioForm(residentes: residentes),
    );
    if (result == true) await _cargar();
  }

  Future<void> _eliminarUsuario(Usuario usuario) async {
    // No permitir eliminar administradores
    if (usuario.rol == Rol.administrador) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No puedes eliminar una cuenta de administrador'),
          backgroundColor: AppTheme.coral,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Eliminar a ${usuario.nombreCompleto}?'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.coralLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_outlined, color: AppTheme.coral, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Esta acción no se puede deshacer. El usuario perderá acceso inmediatamente.',
                      style: TextStyle(fontSize: 12, color: AppTheme.coral),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coral),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _loading = true);
      try {
        await _auth.eliminarUsuario(usuario.id);
        await _cargar();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${usuario.nombreCompleto} eliminado correctamente'),
              backgroundColor: AppTheme.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.coral),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Usuarios del sistema')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _usuarios.isEmpty
              ? const EmptyState(
                  icon: Icons.manage_accounts_outlined,
                  titulo: 'Sin usuarios',
                  subtitulo: 'Crea el primer usuario tocando el botón +',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _usuarios.length,
                  itemBuilder: (ctx, i) => _UsuarioCard(
                    usuario: _usuarios[i],
                    onEliminar: () => _eliminarUsuario(_usuarios[i]),
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_usuarios',
        onPressed: _crearUsuario,
        child: const Icon(Icons.person_add),
      ),
    );
  }
}

// ─── Card de usuario con botón eliminar ───────────────────────────────────

class _UsuarioCard extends StatelessWidget {
  final Usuario usuario;
  final VoidCallback onEliminar;

  const _UsuarioCard({required this.usuario, required this.onEliminar});

  Color get _color {
    switch (usuario.rol) {
      case Rol.administrador: return AppTheme.primary;
      case Rol.celador: return AppTheme.teal;
      case Rol.residente: return AppTheme.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esAdmin = usuario.rol == Rol.administrador;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            AvatarCircle(iniciales: usuario.iniciales, color: _color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(usuario.nombreCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(usuario.email,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Badge rol
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${usuario.rol.emoji} ${usuario.rol.label}',
                style: TextStyle(fontSize: 11, color: _color, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            // Botón eliminar — deshabilitado para admins
            GestureDetector(
              onTap: esAdmin ? null : onEliminar,
              child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  color: esAdmin
                      ? AppTheme.border.withOpacity(0.3)
                      : AppTheme.coralLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: esAdmin ? AppTheme.border : AppTheme.coral,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Formulario crear usuario ──────────────────────────────────────────────

class _UsuarioForm extends StatefulWidget {
  final List<Residente> residentes;
  const _UsuarioForm({required this.residentes});

  @override
  State<_UsuarioForm> createState() => _UsuarioFormState();
}

class _UsuarioFormState extends State<_UsuarioForm> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();
  final _storage = StorageService();

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _aptoCtrl = TextEditingController();

  Rol _rol = Rol.celador;
  bool _guardando = false;
  bool _verPass = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_nombreCtrl, _apellidoCtrl, _emailCtrl, _passCtrl, _telCtrl, _aptoCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _guardando = true; _error = null; });

    try {
      String? residenteId;

      if (_rol == Rol.residente) {
        if (_aptoCtrl.text.trim().isEmpty) {
          setState(() {
            _error = 'El apartamento es requerido para residentes';
            _guardando = false;
          });
          return;
        }
        final residente = Residente(
          id: const Uuid().v4(),
          nombre: _nombreCtrl.text.trim(),
          apellido: _apellidoCtrl.text.trim(),
          apartamento: _aptoCtrl.text.trim(),
          telefono: _telCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          fechaIngreso: DateTime.now(),
        );
        await _storage.agregarResidente(residente);
        residenteId = residente.id;
      }

      await _auth.crearUsuario(
        nombre: _nombreCtrl.text.trim(),
        apellido: _apellidoCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
        rol: _rol,
        residenteId: residenteId,
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() { _error = e.toString(); _guardando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Nuevo usuario',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 16),

              // Selector de rol
              const Text('Rol', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: Rol.values.map((r) {
                  final sel = r == _rol;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _rol = r),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? AppTheme.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: sel ? AppTheme.primary : AppTheme.border,
                            width: sel ? 1.5 : 0.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(r.emoji, style: const TextStyle(fontSize: 18)),
                            const SizedBox(height: 2),
                            Text(r.label,
                              style: TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w600,
                                color: sel ? Colors.white : AppTheme.textSecondary,
                              )),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Nombre y apellido
              Row(
                children: [
                  Expanded(child: _Campo(label: 'Nombre', ctrl: _nombreCtrl, required: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _Campo(label: 'Apellido', ctrl: _apellidoCtrl, required: true)),
                ],
              ),
              const SizedBox(height: 12),

              _Campo(
                label: 'Correo electrónico',
                ctrl: _emailCtrl,
                required: true,
                keyboardType: TextInputType.emailAddress,
                hint: 'usuario@correo.com',
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _passCtrl,
                obscureText: !_verPass,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  hintText: 'Mínimo 6 caracteres',
                  suffixIcon: IconButton(
                    icon: Icon(_verPass ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                    onPressed: () => setState(() => _verPass = !_verPass),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Requerido';
                  if (v.trim().length < 6) return 'Mínimo 6 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Campos extra para residente
              if (_rol == Rol.residente) ...[
                Row(
                  children: [
                    Expanded(child: _Campo(
                      label: 'Teléfono', ctrl: _telCtrl,
                      keyboardType: TextInputType.phone, required: true,
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: _Campo(
                      label: 'Apartamento', ctrl: _aptoCtrl,
                      required: true, hint: 'Ej: 101',
                    )),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.tealLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.teal, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Se creará automáticamente el perfil del residente en el sistema.',
                          style: TextStyle(fontSize: 12, color: AppTheme.teal),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.coralLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppTheme.coral, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!,
                        style: const TextStyle(color: AppTheme.coral, fontSize: 13))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardar,
                  child: _guardando
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Crear ${_rol.label.toLowerCase()}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool required;
  final TextInputType? keyboardType;
  final String? hint;

  const _Campo({required this.label, required this.ctrl,
    this.required = false, this.keyboardType, this.hint});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null
          : null,
    );
  }
}
