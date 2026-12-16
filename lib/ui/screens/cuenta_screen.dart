import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/database/app_database.dart';
import '../../data/services/cuenta_service.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';

enum _ModoCuenta { iniciar, registro, recuperar }

/// Pantalla de cuenta: registro, inicio de sesión, recuperación de
/// contraseña y perfil privado. Las cuentas son locales y reales: las
/// contraseñas se guardan con hash PBKDF2 y sal aleatoria, nunca en claro.
class CuentaScreen extends ConsumerStatefulWidget {
  const CuentaScreen({super.key});

  @override
  ConsumerState<CuentaScreen> createState() => _CuentaScreenState();
}

class _CuentaScreenState extends ConsumerState<CuentaScreen> {
  _ModoCuenta _modo = _ModoCuenta.iniciar;
  final _id = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _nombre = TextEditingController();
  final _apellidos = TextEditingController();
  final _codigo = TextEditingController();
  final _nuevaPassword = TextEditingController();
  final _passActual = TextEditingController();
  final _passNueva = TextEditingController();
  bool _ocupado = false;
  bool _ocultarPassword = true;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _id,
      _password,
      _username,
      _email,
      _nombre,
      _apellidos,
      _codigo,
      _nuevaPassword,
      _passActual,
      _passNueva,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sesion = ref.watch(sesionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Cuenta y perfil')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: sesion.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _aviso(
              context,
              'No se pudo leer la sesión. Puedes iniciar sesión de nuevo.',
            ),
            data: (estado) => estado.autenticado
                ? _vistaPerfil(context, estado)
                : _vistaAuth(context, estado),
          ),
        ),
      ),
    );
  }

  Widget _aviso(BuildContext context, String texto) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(texto, textAlign: TextAlign.center),
      );

  // ------------------------------------------------------------------
  // Formularios de autenticación
  // ------------------------------------------------------------------

  Widget _vistaAuth(BuildContext context, SesionEstado estado) {
    final esRegistro = _modo == _ModoCuenta.registro;
    final esRecuperar = _modo == _ModoCuenta.recuperar;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          esRecuperar
              ? 'Recuperar acceso'
              : esRegistro
                  ? 'Crear tu cuenta'
                  : 'Entrar en TEVISTO',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Tu cuenta y tu perfil se guardan solo en este dispositivo. '
          'Las contraseñas se almacenan con hash seguro, nunca en claro.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (estado.error != null && !esRegistro) ...[
          const SizedBox(height: 8),
          Text(
            estado.error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        if (esRecuperar) ...[
          TextField(
            controller: _id,
            decoration: const InputDecoration(
              labelText: 'Usuario o correo',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _codigo,
            decoration: const InputDecoration(
              labelText: 'Código de recuperación',
              helperText: 'Te lo mostramos al crear la cuenta (XXXX-XXXX-…).',
              prefixIcon: Icon(Icons.key_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nuevaPassword,
            obscureText: _ocultarPassword,
            decoration: InputDecoration(
              labelText: 'Nueva contraseña (mínimo 8 caracteres)',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _ocultarPassword = !_ocultarPassword),
                icon: Icon(_ocultarPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
              ),
            ),
          ),
        ] else if (esRegistro) ...[
          TextField(
            controller: _username,
            decoration: const InputDecoration(
              labelText: 'Nombre de usuario',
              helperText: '3-30 caracteres: letras, números, punto, guion o _',
              prefixIcon: Icon(Icons.alternate_email),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _password,
            obscureText: _ocultarPassword,
            decoration: InputDecoration(
              labelText: 'Contraseña (mínimo 8 caracteres)',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _ocultarPassword = !_ocultarPassword),
                icon: Icon(_ocultarPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nombre,
                  decoration: const InputDecoration(
                    labelText: 'Nombre (opcional)',
                    hintText: 'Así te saludaremos',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _apellidos,
                  decoration: const InputDecoration(labelText: 'Apellidos'),
                ),
              ),
            ],
          ),
        ] else ...[
          TextField(
            controller: _id,
            decoration: const InputDecoration(
              labelText: 'Usuario o correo',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _password,
            obscureText: _ocultarPassword,
            onSubmitted: (_) => _ejecutar(),
            decoration: InputDecoration(
              labelText: 'Contraseña',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _ocultarPassword = !_ocultarPassword),
                icon: Icon(_ocultarPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
              ),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('cuenta-principal'),
          onPressed: _ocupado ? null : _ejecutar,
          icon: _ocupado
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(esRegistro
                  ? Icons.person_add_alt_1_outlined
                  : esRecuperar
                      ? Icons.lock_reset
                      : Icons.login),
          label: Text(esRegistro
              ? 'Crear cuenta'
              : esRecuperar
                  ? 'Restablecer contraseña'
                  : 'Entrar'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            if (!esRegistro)
              TextButton(
                onPressed: _ocupado
                    ? null
                    : () => setState(() {
                          _modo = _ModoCuenta.registro;
                          _error = null;
                        }),
                child: const Text('Crear cuenta nueva'),
              ),
            if (!esRegistro && !esRecuperar)
              TextButton(
                onPressed: _ocupado
                    ? null
                    : () => setState(() {
                          _modo = _ModoCuenta.recuperar;
                          _error = null;
                        }),
                child: const Text('He olvidado mi contraseña'),
              ),
            if (esRegistro || esRecuperar)
              TextButton(
                onPressed: _ocupado
                    ? null
                    : () => setState(() {
                          _modo = _ModoCuenta.iniciar;
                          _error = null;
                        }),
                child: const Text('Volver a entrar'),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _ejecutar() async {
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final notifier = ref.read(sesionProvider.notifier);
      switch (_modo) {
        case _ModoCuenta.iniciar:
          await notifier.iniciarSesion(
            identificador: _id.text,
            password: _password.text,
          );
        case _ModoCuenta.registro:
          final res = await notifier.registrar(
            username: _username.text,
            email: _email.text,
            password: _password.text,
            nombre: _nombre.text,
            apellidos: _apellidos.text,
          );
          final user = res.usuario.username;
          final pass = _password.text;
          await notifier.iniciarSesion(
            identificador: user,
            password: pass,
          );
          if (mounted) {
            await _mostrarCodigo(
              'Guarda tu código de recuperación',
              'Sin servidor de correo, este código es la única forma de '
                  'recuperar tu cuenta si olvidas la contraseña. Se muestra '
                  'una sola vez:',
              res.codigoRecuperacion,
            );
          }
        case _ModoCuenta.recuperar:
          final nuevo = await notifier.restablecerPassword(
            identificador: _id.text,
            codigoRecuperacion: _codigo.text,
            nuevaPassword: _nuevaPassword.text,
          );
          if (mounted) {
            await _mostrarCodigo(
              'Contraseña actualizada',
              'Tu código de recuperación anterior ya no sirve. Este es el '
                  'nuevo código:',
              nuevo,
            );
          }
          setState(() {
            _modo = _ModoCuenta.iniciar;
            _password.clear();
            _codigo.clear();
            _nuevaPassword.clear();
          });
      }
    } on ErrorCuenta catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo completar la operación.');
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _mostrarCodigo(
    String titulo,
    String mensaje,
    String codigo,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mensaje),
            const SizedBox(height: 12),
            SelectableText(
              codigo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Lo he guardado'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Perfil de la sesión actual
  // ------------------------------------------------------------------

  Widget _vistaPerfil(BuildContext context, SesionEstado estado) {
    final perfil = estado.perfil;
    final usuario = estado.usuario;
    final nombre = estado.nombreCompleto;
    final iniciales = estado.iniciales;
    final foto = perfil?.fotoPath;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: CircleAvatar(
            radius: 42,
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            backgroundImage:
                foto != null && File(foto).existsSync() ? FileImage(File(foto)) : null,
            child: Text(
              iniciales,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w800,
                fontSize: 26,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          nombre.isEmpty ? 'Tu cuenta' : nombre,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (usuario != null) ...[
          const SizedBox(height: 4),
          Text(
            '@${usuario.username} · ${usuario.email}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (estado.desdeCache && estado.error != null) ...[
          const SizedBox(height: 8),
          Text(
            estado.error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        if (perfil != null && usuario != null) ...[
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Editar perfil'),
                  subtitle: const Text(
                      'Nombre, foto, medidas, tallas y preferencias'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EditarPerfilScreen(
                        perfil: perfil,
                        usuario: usuario,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_reset),
                  title: const Text('Cambiar contraseña'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _cambiarPassword(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        OutlinedButton.icon(
          key: const Key('cuenta-cerrar-sesion'),
          onPressed: () async {
            await ref.read(sesionProvider.notifier).cerrarSesion();
            if (!context.mounted) return;
            setState(() {
              _modo = _ModoCuenta.iniciar;
              _password.clear();
              _id.clear();
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sesión cerrada.')),
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }

  Future<void> _cambiarPassword(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Cambiar contraseña'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _passActual,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Contraseña actual'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passNueva,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Nueva contraseña (mínimo 8)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(sesionProvider.notifier).cambiarPassword(
                        actual: _passActual.text,
                        nueva: _passNueva.text,
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                } on ErrorCuenta catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(e.mensaje)),
                    );
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && context.mounted) {
      _passActual.clear();
      _passNueva.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contraseña actualizada.')),
      );
    }
  }
}

/// Edición del perfil privado: datos personales, medidas opcionales, tallas
/// habituales, preferencias de armario y estilo. Nada se comparte.
class EditarPerfilScreen extends ConsumerStatefulWidget {
  const EditarPerfilScreen({
    super.key,
    required this.perfil,
    required this.usuario,
  });

  final PerfilUsuario perfil;
  final Usuario usuario;

  @override
  ConsumerState<EditarPerfilScreen> createState() =>
      _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends ConsumerState<EditarPerfilScreen> {
  late final TextEditingController _nombre;
  late final TextEditingController _apellidos;
  late final TextEditingController _username;
  late final TextEditingController _email;
  late final TextEditingController _altura;
  late final TextEditingController _pecho;
  late final TextEditingController _cintura;
  late final TextEditingController _cadera;
  late final TextEditingController _tallaSuperior;
  late final TextEditingController _tallaInferior;
  late final TextEditingController _tallaCalzado;
  late final TextEditingController _preferencias;
  late final TextEditingController _coloresFavoritos;
  late final TextEditingController _coloresRechazados;
  DateTime? _fechaNacimiento;
  Estilo? _estilo;
  int? _formalidad;
  String? _fotoPath;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.perfil;
    _nombre = TextEditingController(text: p.nombre ?? '');
    _apellidos = TextEditingController(text: p.apellidos ?? '');
    _username = TextEditingController(text: widget.usuario.username);
    _email = TextEditingController(text: widget.usuario.email);
    _altura = TextEditingController(text: _num(p.alturaCm));
    _pecho = TextEditingController(text: _num(p.pechoCm));
    _cintura = TextEditingController(text: _num(p.cinturaCm));
    _cadera = TextEditingController(text: _num(p.caderaCm));
    _tallaSuperior = TextEditingController(text: p.tallaSuperior ?? '');
    _tallaInferior = TextEditingController(text: p.tallaInferior ?? '');
    _tallaCalzado = TextEditingController(text: p.tallaCalzado ?? '');
    _preferencias = TextEditingController(text: p.preferenciasArmario ?? '');
    _coloresFavoritos =
        TextEditingController(text: p.coloresFavoritos);
    _coloresRechazados =
        TextEditingController(text: p.coloresRechazados);
    _fechaNacimiento = p.fechaNacimiento;
    _estilo = p.estiloPreferido;
    _formalidad = p.formalidadHabitual;
    _fotoPath = p.fotoPath;
  }

  static String _num(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _apellidos,
      _username,
      _email,
      _altura,
      _pecho,
      _cintura,
      _cadera,
      _tallaSuperior,
      _tallaInferior,
      _tallaCalzado,
      _preferencias,
      _coloresFavoritos,
      _coloresRechazados,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _parsear(TextEditingController c) {
    final t = c.text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Datos privados: se guardan solo en tu dispositivo y no se '
                'comparten con nadie. El nombre es el que aparece en el saludo.',
                style: TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHigh,
                      backgroundImage: _fotoPath != null &&
                              File(_fotoPath!).existsSync()
                          ? FileImage(File(_fotoPath!))
                          : null,
                      child: _fotoPath == null ||
                              !File(_fotoPath!).existsSync()
                          ? const Icon(Icons.person_outline, size: 34)
                          : null,
                    ),
                    IconButton.filled(
                      tooltip: 'Elegir foto de perfil',
                      onPressed: _elegirFoto,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('perfil-nombre'),
                controller: _nombre,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _apellidos,
                decoration: const InputDecoration(labelText: 'Apellidos'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _username,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de usuario',
                        prefixText: '@',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration:
                          const InputDecoration(labelText: 'Correo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cake_outlined),
                title: Text(_fechaNacimiento == null
                    ? 'Fecha de nacimiento (opcional)'
                    : 'Nacimiento: ${_fechaNacimiento!.day}/${_fechaNacimiento!.month}/${_fechaNacimiento!.year}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_fechaNacimiento != null)
                      IconButton(
                        tooltip: 'Quitar fecha',
                        onPressed: () =>
                            setState(() => _fechaNacimiento = null),
                        icon: const Icon(Icons.clear),
                      ),
                    TextButton(
                      onPressed: _elegirFecha,
                      child: const Text('Elegir'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text('Medidas corporales (opcionales, en cm)',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _campoNum(_altura, 'Altura')),
                  const SizedBox(width: 8),
                  Expanded(child: _campoNum(_pecho, 'Pecho')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _campoNum(_cintura, 'Cintura')),
                  const SizedBox(width: 8),
                  Expanded(child: _campoNum(_cadera, 'Cadera')),
                ],
              ),
              const SizedBox(height: 14),
              Text('Tallas habituales', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tallaSuperior,
                      decoration: const InputDecoration(
                          labelText: 'Superior', hintText: 'Ej.: M'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _tallaInferior,
                      decoration: const InputDecoration(
                          labelText: 'Inferior', hintText: 'Ej.: 32'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _tallaCalzado,
                      decoration: const InputDecoration(
                          labelText: 'Calzado', hintText: 'Ej.: 42'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Preferencias de armario',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _preferencias,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Qué te gusta llevar o evitar',
                  hintText: 'Ej.: prendas cómodas, pocos estampados…',
                ),
              ),
              const SizedBox(height: 12),
              Text('Estilo preferido', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final e in Estilo.values)
                    ChoiceChip(
                      label: Text(e.etiqueta),
                      selected: _estilo == e,
                      onSelected: (s) =>
                          setState(() => _estilo = s ? e : null),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _coloresFavoritos,
                      decoration: const InputDecoration(
                        labelText: 'Colores favoritos (HEX)',
                        hintText: '#1A2A5E,#FAFAFA',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _coloresRechazados,
                      decoration: const InputDecoration(
                        labelText: 'Colores a evitar (HEX)',
                        hintText: '#D32F2F',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(_formalidad == null
                        ? 'Formalidad habitual: sin definir'
                        : 'Formalidad habitual: $_formalidad de 5'),
                  ),
                  Switch(
                    value: _formalidad != null,
                    onChanged: (v) =>
                        setState(() => _formalidad = v ? 3 : null),
                  ),
                ],
              ),
              if (_formalidad != null)
                Slider(
                  min: 1,
                  max: 5,
                  divisions: 4,
                  value: _formalidad!.toDouble(),
                  label: '$_formalidad',
                  onChanged: (v) => setState(() => _formalidad = v.round()),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('perfil-guardar'),
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text('Guardar perfil'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campoNum(TextEditingController c, String label) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      );

  Future<void> _elegirFecha() async {
    final ahora = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaNacimiento ?? DateTime(ahora.year - 25),
      firstDate: DateTime(1900),
      lastDate: ahora,
    );
    if (fecha != null && mounted) {
      setState(() => _fechaNacimiento = fecha);
    }
  }

  Future<void> _elegirFoto() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        imageQuality: 85,
      );
      if (x == null || !mounted) return;
      final bytes = await x.readAsBytes();
      final base = await getApplicationSupportDirectory();
      final carpeta = Directory(p.join(base.path, 'perfil'));
      if (!await carpeta.exists()) await carpeta.create(recursive: true);
      final ext = p.extension(x.path).isEmpty ? '.jpg' : p.extension(x.path);
      final destino = p.join(
        carpeta.path,
        'perfil_${widget.usuario.id}${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await File(destino).writeAsBytes(bytes);
      if (!mounted) return;
      final anterior = _fotoPath;
      setState(() => _fotoPath = destino);
      if (anterior != null &&
          anterior != destino &&
          anterior.contains('${p.separator}perfil${p.separator}')) {
        try {
          final f = File(anterior);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo usar esa foto: $e')),
        );
      }
    }
  }

  Future<void> _guardar() async {
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final p = widget.perfil;
      final actualizado = PerfilUsuario(
        id: p.id,
        usuarioId: p.usuarioId,
        nombre: _limpiar(_nombre.text),
        apellidos: _limpiar(_apellidos.text),
        fotoPath: _limpiar(_fotoPath),
        fechaNacimiento: _fechaNacimiento,
        alturaCm: _parsear(_altura),
        pechoCm: _parsear(_pecho),
        cinturaCm: _parsear(_cintura),
        caderaCm: _parsear(_cadera),
        tallaSuperior: _limpiar(_tallaSuperior.text),
        tallaInferior: _limpiar(_tallaInferior.text),
        tallaCalzado: _limpiar(_tallaCalzado.text),
        preferenciasArmario: _limpiar(_preferencias.text),
        estiloPreferido: _estilo,
        coloresFavoritos: _normalizarColores(_coloresFavoritos.text),
        coloresRechazados: _normalizarColores(_coloresRechazados.text),
        formalidadHabitual: _formalidad?.clamp(1, 5),
        privado: true,
        actualizado: DateTime.now(),
      );
      final notifier = ref.read(sesionProvider.notifier);
      await notifier.actualizarPerfil(actualizado);
      final userNuevo = _username.text.trim().toLowerCase();
      final emailNuevo = _email.text.trim().toLowerCase();
      if (userNuevo != widget.usuario.username ||
          emailNuevo != widget.usuario.email) {
        await notifier.actualizarCredenciales(
          username: userNuevo,
          email: emailNuevo,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil guardado.')),
        );
      }
    } on ErrorCuenta catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo guardar el perfil.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  static String? _limpiar(String? valor) {
    final t = valor?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static String _normalizarColores(String texto) {
    final salida = <String>[];
    for (final parte in texto.split(RegExp(r'[,\s]+'))) {
      final t = parte.trim().toUpperCase();
      if (RegExp(r'^#[0-9A-F]{6}$').hasMatch(t) && !salida.contains(t)) {
        salida.add(t);
      }
    }
    return salida.join(',');
  }
}
