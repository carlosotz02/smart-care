// =====================================================================
// supabase_service.dart
// Capa de autenticación y acceso a Supabase.
//
// Requiere en pubspec.yaml:
//   supabase_flutter: ^2.6.0   (revisa la última versión en pub.dev)
//
// ANTES DE PROBAR: reemplaza projectUrl y anonKey abajo con los tuyos.
// Los encuentras en tu proyecto de Supabase -> Settings -> API.
// La anonKey es pública y segura de incluir en la app (para eso están
// las políticas RLS que ya armamos - ella sola no da acceso a nada
// que las políticas no permitan).
// =====================================================================

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // TODO: reemplazar con los datos reales de tu proyecto Supabase
  static const projectUrl = 'https://okovdxfipqiqqiqrunhi.supabase.co';
  static const anonKey = 'sb_publishable_JEuzljNKBAYGKMYXSbW1Bw_vrQVtAmq';

  static Future<void> inicializar() async {
    await Supabase.initialize(url: projectUrl, anonKey: anonKey);
  }
}

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;
 
  // ---------------------------------------------------------------
  // LOGIN
  // ---------------------------------------------------------------
  Future<String?> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      await _client.auth.signInWithPassword(email: correo, password: contrasena);
      return null; // null = sin error
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'No se pudo iniciar sesión. Revisa tu conexión.';
    }
  }
 
  // ---------------------------------------------------------------
  // REGISTRO
  // Crea el usuario en auth.users y su fila en 'perfiles' en un solo paso.
  // ---------------------------------------------------------------
  Future<String?> registrarUsuario({
    required String nombreCompleto,
    required String correo,
    required String contrasena,
  }) async {
    try {
      final respuesta = await _client.auth.signUp(
        email: correo,
        password: contrasena,
      );
 
      final usuario = respuesta.user;
      if (usuario == null) {
        return 'No se pudo crear la cuenta, intenta de nuevo.';
      }
 
      // NOTA: si en tu proyecto Supabase tienes activa la confirmación
      // por correo (Authentication -> Settings -> "Confirm email"),
      // usuario.id ya existe aunque el correo no esté confirmado, así
      // que este insert funciona igual. Si prefieres esperar a que
      // confirmen su correo antes de crear el perfil, esto se movería
      // a un paso posterior (te aviso si prefieres esa variante).
      await _client.from('perfiles').insert({
        'id': usuario.id,
        'rol': 'usuario',
        'nombre_completo': nombreCompleto,
        'correo': correo,
      });
 
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'No se pudo completar el registro. Intenta de nuevo.';
    }
  }
 
  Future<void> cerrarSesion() => _client.auth.signOut();
 
  bool get haySesionActiva => _client.auth.currentSession != null;
 
  // ---------------------------------------------------------------
  // FAMILIAR: entrada rápida con cuenta anónima (solo nombre, sin
  // correo/contraseña). Menos fricción para alguien que solo quiere
  // escanear un código y empezar a ver a su familiar.
  //
  // Trade-off honesto: si el familiar borra la app o cambia de
  // celular, pierde el acceso a esta cuenta anónima (no hay forma de
  // "recuperarla" porque no tiene correo). Para el usuario/paciente
  // esto no aplica - su cuenta sí es completa con correo y contraseña.
  // ---------------------------------------------------------------
  Future<String?> registrarFamiliarAnonimo(String nombre) async {
    try {
      final respuesta = await _client.auth.signInAnonymously();
      final usuario = respuesta.user;
      if (usuario == null) return 'No se pudo crear la cuenta';
 
      await _client.from('perfiles').upsert({
        'id': usuario.id,
        'rol': 'familiar',
        'nombre_completo': nombre,
        'correo': null,
      });
 
      return null;
    } catch (e) {
      return 'No se pudo continuar. Intenta de nuevo.';
    }
  }
 
  /// Trae al primer usuario que este familiar está cuidando, con sus
  /// últimos vitales, eventos, medicación y estado de conexión.
  /// (Si en el futuro un familiar cuida a varias personas, aquí se
  /// agrega selector - por ahora es 1:1.)
  Future<Map<String, dynamic>?> obtenerUsuarioCuidado() async {
    final familiar = _client.auth.currentUser;
    if (familiar == null) return null;
    try {
      final vinculos = await _client
          .from('family_links')
          .select('usuario_id, perfiles!family_links_usuario_id_fkey(nombre_completo)')
          .eq('familiar_id', familiar.id)
          .eq('estado', 'conectado')
          .limit(1);
 
      if (vinculos.isEmpty) return null;
      final usuarioId = vinculos.first['usuario_id'] as String;
      final nombre = (vinculos.first['perfiles'] as Map<String, dynamic>?)?['nombre_completo'] as String?;
 
      final resultados = await Future.wait([
        _client.from('signos_vitales').select().eq('usuario_id', usuarioId).order('registrado_en', ascending: false).limit(1),
        _client.from('eventos').select().eq('usuario_id', usuarioId).order('creado_en', ascending: false).limit(5),
        _client.from('dispositivos').select().eq('usuario_id', usuarioId).order('ultima_conexion', ascending: false).limit(1),
        _client.from('medicamentos').select().eq('usuario_id', usuarioId).eq('activo', true).order('hora', ascending: true),
      ]);
 
      final vitalesFilas = resultados[0] as List;
      final eventosFilas = resultados[1] as List;
      final dispositivosFilas = resultados[2] as List;
      final medicamentosFilas = resultados[3] as List;
 
      // Conexión reciente = visto en los últimos 10 minutos
      bool conectado = false;
      if (dispositivosFilas.isNotEmpty && dispositivosFilas.first['ultima_conexion'] != null) {
        final ultimaConexion = DateTime.tryParse(dispositivosFilas.first['ultima_conexion']);
        if (ultimaConexion != null) {
          conectado = DateTime.now().difference(ultimaConexion).inMinutes < 10;
        }
      }
 
      // El evento más reciente que sí tenga coordenadas (para el mapa)
      final eventoConUbicacion = eventosFilas.cast<Map<String, dynamic>>().firstWhere(
            (e) => e['latitud'] != null && e['longitud'] != null,
            orElse: () => {},
          );
 
      return {
        'usuario_id': usuarioId,
        'nombre_completo': nombre,
        'conectado': conectado,
        'ultimos_vitales': vitalesFilas.isNotEmpty ? vitalesFilas.first : null,
        'eventos': List<Map<String, dynamic>>.from(eventosFilas),
        'evento_con_ubicacion': eventoConUbicacion.isEmpty ? null : eventoConUbicacion,
        'proximo_medicamento': medicamentosFilas.isNotEmpty ? medicamentosFilas.first : null,
      };
    } catch (e) {
      return null;
    }
  }
 
  // ---------------------------------------------------------------
  // CUESTIONARIO DE SALUD INICIAL (solo se llena una vez, al registrarse)
  // ---------------------------------------------------------------
  Future<String?> guardarPerfilSalud({
    required int edad,
    required double pesoKg,
    required double alturaCm,
    required List<String> enfermedadesCronicas,
    String? enfermedadOtra,
    required String medicamentosHabituales,
    required String motivoUso,
  }) async {
    try {
      final usuario = _client.auth.currentUser;
      if (usuario == null) return 'No hay sesión activa';
 
      await _client.from('perfil_salud').upsert({
        'usuario_id': usuario.id,
        'edad': edad,
        'peso_kg': pesoKg,
        'altura_cm': alturaCm,
        'enfermedades_cronicas': enfermedadesCronicas,
        'enfermedad_otra': enfermedadOtra,
        'medicamentos_habituales': medicamentosHabituales,
        'motivo_uso': motivoUso,
      });
 
      return null;
    } catch (e) {
      return 'No se pudo guardar tu información de salud. Intenta de nuevo.';
    }
  }
 
  // ---------------------------------------------------------------
  // HOME: datos para el dashboard
  // ---------------------------------------------------------------
 
  Future<Map<String, dynamic>?> obtenerPerfil() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return null;
    try {
      return await _client.from('perfiles').select().eq('id', usuario.id).single();
    } catch (e) {
      return null;
    }
  }
 
  /// Último registro de signos vitales (para las 3 tarjetas de arriba)
  Future<Map<String, dynamic>?> obtenerUltimosVitales() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return null;
    try {
      final filas = await _client
          .from('signos_vitales')
          .select()
          .eq('usuario_id', usuario.id)
          .order('registrado_en', ascending: false)
          .limit(1);
      return filas.isEmpty ? null : filas.first;
    } catch (e) {
      return null;
    }
  }
 
  /// Últimos N registros para el gráfico de tendencia (más antiguo primero)
  Future<List<Map<String, dynamic>>> obtenerHistorialVitales({int limite = 12}) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client
          .from('signos_vitales')
          .select()
          .eq('usuario_id', usuario.id)
          .order('registrado_en', ascending: false)
          .limit(limite);
      return List<Map<String, dynamic>>.from(filas).reversed.toList();
    } catch (e) {
      return [];
    }
  }
 
  /// El medicamento activo más próximo (simplificado: el de hora más
  /// cercana a partir de ahora; si ya pasaron todas hoy, el primero).
  Future<Map<String, dynamic>?> obtenerProximoMedicamento() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return null;
    try {
      final filas = await _client
          .from('medicamentos')
          .select()
          .eq('usuario_id', usuario.id)
          .eq('activo', true)
          .order('hora', ascending: true);
      if (filas.isEmpty) return null;
 
      final ahora = DateTime.now();
      final ahoraMinutos = ahora.hour * 60 + ahora.minute;
 
      Map<String, dynamic>? proximo;
      int mejorDiferencia = 24 * 60 + 1;
 
      for (final fila in filas) {
        final horaTexto = fila['hora'] as String; // formato "HH:MM:SS"
        final partes = horaTexto.split(':');
        final minutos = int.parse(partes[0]) * 60 + int.parse(partes[1]);
        final diferencia = minutos >= ahoraMinutos
            ? minutos - ahoraMinutos
            : (24 * 60 - ahoraMinutos) + minutos;
        if (diferencia < mejorDiferencia) {
          mejorDiferencia = diferencia;
          proximo = fila;
        }
      }
      return proximo ?? filas.first;
    } catch (e) {
      return null;
    }
  }
 
  Future<bool> confirmarTomaMedicamento(String medicamentoId) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return false;
    try {
      await _client.from('tomas_medicamento').insert({
        'medicamento_id': medicamentoId,
        'usuario_id': usuario.id,
        'estado': 'tomado',
        'confirmado_en': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }
 
  /// Últimos N eventos (caídas, alertas de signos, SOS)
  Future<List<Map<String, dynamic>>> obtenerUltimosEventos({int limite = 3}) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client
          .from('eventos')
          .select()
          .eq('usuario_id', usuario.id)
          .order('creado_en', ascending: false)
          .limit(limite);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
 
  // ---------------------------------------------------------------
  // SALUD: histórico filtrado por rango de fechas (Hoy / Semana / Mes)
  // ---------------------------------------------------------------
  Future<List<Map<String, dynamic>>> obtenerVitalesEnRango(DateTime desde) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client
          .from('signos_vitales')
          .select()
          .eq('usuario_id', usuario.id)
          .gte('registrado_en', desde.toIso8601String())
          .order('registrado_en', ascending: true);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
 
  // ---------------------------------------------------------------
  // MEDICACIÓN: lista completa + estado de hoy + CRUD
  // ---------------------------------------------------------------
  Future<List<Map<String, dynamic>>> obtenerMedicamentos() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client
          .from('medicamentos')
          .select()
          .eq('usuario_id', usuario.id)
          .eq('activo', true)
          .order('hora', ascending: true);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
 
  /// IDs de medicamentos ya confirmados hoy (para marcar "Tomado" en la lista)
  Future<Set<String>> obtenerIdsTomadosHoy() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return {};
    try {
      final hoy = DateTime.now();
      final fechaHoy = '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}';
      final filas = await _client
          .from('tomas_medicamento')
          .select('medicamento_id')
          .eq('usuario_id', usuario.id)
          .eq('fecha', fechaHoy)
          .eq('estado', 'tomado');
      return filas.map<String>((f) => f['medicamento_id'] as String).toSet();
    } catch (e) {
      return {};
    }
  }
 
  Future<String?> crearMedicamento({
    required String nombre,
    required String dosis,
    required String hora, // formato "HH:MM:00"
    required String frecuencia,
    String? notas,
  }) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return 'No hay sesión activa';
    try {
      await _client.from('medicamentos').insert({
        'usuario_id': usuario.id,
        'nombre': nombre,
        'dosis': dosis,
        'hora': hora,
        'frecuencia': frecuencia,
        'notas': notas,
      });
      return null;
    } catch (e) {
      return 'No se pudo guardar el medicamento';
    }
  }
 
  Future<String?> actualizarMedicamento({
    required String id,
    required String nombre,
    required String dosis,
    required String hora,
    required String frecuencia,
    String? notas,
  }) async {
    try {
      await _client.from('medicamentos').update({
        'nombre': nombre,
        'dosis': dosis,
        'hora': hora,
        'frecuencia': frecuencia,
        'notas': notas,
      }).eq('id', id);
      return null;
    } catch (e) {
      return 'No se pudo actualizar el medicamento';
    }
  }
 
  /// Borrado suave: lo marca inactivo en vez de eliminarlo, así el
  /// historial de tomas pasadas no se pierde.
  Future<bool> eliminarMedicamento(String id) async {
    try {
      await _client.from('medicamentos').update({'activo': false}).eq('id', id);
      return true;
    } catch (e) {
      return false;
    }
  }
 
  // ---------------------------------------------------------------
  // AJUSTES: familiares vinculados + código de invitación
  // ---------------------------------------------------------------
  Future<String?> actualizarNombre(String nuevoNombre) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return 'No hay sesión activa';
    try {
      await _client.from('perfiles').update({'nombre_completo': nuevoNombre}).eq('id', usuario.id);
      return null;
    } catch (e) {
      return 'No se pudo actualizar el nombre';
    }
  }
 
  /// Familiares vinculados a este usuario, con su nombre desde 'perfiles'
  Future<List<Map<String, dynamic>>> obtenerFamiliaresVinculados() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client
          .from('family_links')
          .select('id, estado, creado_en, perfiles!family_links_familiar_id_fkey(nombre_completo, correo)')
          .eq('usuario_id', usuario.id);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
 
  /// Genera un código de invitación nuevo (invalida los anteriores)
  Future<String?> generarCodigoInvitacion() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return null;
    try {
      final resultado = await _client.rpc('generar_codigo_invitacion', params: {'p_usuario_id': usuario.id});
      return resultado as String?;
    } catch (e) {
      return null;
    }
  }
 
  Future<bool> eliminarVinculoFamiliar(String familyLinkId) async {
    try {
      await _client.from('family_links').delete().eq('id', familyLinkId);
      return true;
    } catch (e) {
      return false;
    }
  }
 
  /// Usado por el FAMILIAR al escanear el QR. Devuelve el nombre del
  /// usuario vinculado (para mostrar "Ahora cuidas a: X"), o un mensaje
  /// de error si el código es inválido/expirado.
  Future<({String? nombre, String? error})> vincularFamiliar(String codigo) async {
    try {
      final resultado = await _client.rpc('vincular_familiar', params: {'p_codigo': codigo});
      final fila = (resultado as List).isNotEmpty ? resultado.first : null;
      if (fila == null) return (nombre: null, error: 'No se pudo vincular');
      return (nombre: fila['nombre_completo'] as String?, error: null);
    } on PostgrestException catch (e) {
      return (nombre: null, error: e.message);
    } catch (e) {
      return (nombre: null, error: 'Código inválido o expirado');
    }
  }
 
  // ---------------------------------------------------------------
  // AJUSTES: contactos de emergencia
  // ---------------------------------------------------------------
  Future<List<Map<String, dynamic>>> obtenerContactosEmergencia() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client
          .from('contactos_emergencia')
          .select()
          .eq('usuario_id', usuario.id)
          .order('creado_en', ascending: true);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
 
  Future<String?> crearContactoEmergencia({
    required String nombre,
    required String telefono,
    String? relacion,
  }) async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return 'No hay sesión activa';
    try {
      await _client.from('contactos_emergencia').insert({
        'usuario_id': usuario.id,
        'nombre': nombre,
        'telefono': telefono,
        'relacion': relacion,
      });
      return null;
    } catch (e) {
      return 'No se pudo guardar el contacto';
    }
  }
 
  Future<bool> eliminarContactoEmergencia(String id) async {
    try {
      await _client.from('contactos_emergencia').delete().eq('id', id);
      return true;
    } catch (e) {
      return false;
    }
  }
 
  /// Usado por el FAMILIAR para ver los contactos de emergencia del
  /// usuario que cuida (RLS ya permite esta lectura vía es_familiar_de)
  Future<List<Map<String, dynamic>>> obtenerContactosEmergenciaDe(String usuarioId) async {
    try {
      final filas = await _client
          .from('contactos_emergencia')
          .select()
          .eq('usuario_id', usuarioId)
          .order('creado_en', ascending: true);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
 
  // ---------------------------------------------------------------
  // AJUSTES: dispositivos vinculados
  // ---------------------------------------------------------------
  Future<List<Map<String, dynamic>>> obtenerDispositivos() async {
    final usuario = _client.auth.currentUser;
    if (usuario == null) return [];
    try {
      final filas = await _client.from('dispositivos').select().eq('usuario_id', usuario.id);
      return List<Map<String, dynamic>>.from(filas);
    } catch (e) {
      return [];
    }
  }
}