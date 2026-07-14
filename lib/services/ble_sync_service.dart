// =====================================================================
// ble_sync_service.dart
// Capa de sincronización con la pulsera SmartCare.
//
// Requiere en pubspec.yaml:
//   flutter_blue_plus: ^1.32.12   (revisa la última versión en pub.dev)
//
// Uso típico desde cualquier pantalla:
//   final bleService = BleSyncService();
//   await bleService.conectar();
//   bleService.vitales.listen((v) => print(v.ritmoCardiaco));
//   bleService.alertas.listen((a) => print(a.tipo));
// =====================================================================

import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

// ---------------------------------------------------------------
// UUIDs - deben coincidir EXACTO con los del firmware .ino
// ---------------------------------------------------------------
class SmartCareBleUuids {
  static const servicio = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  static const vitales = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
  static const alerta = "0aad1c56-1e7e-4f6d-9c3a-1a6f0f6c9a11";
  static const hora = "1c95d5e3-d8f7-413a-bf3d-7a2b2ee4c9b6";
  static const perfil = "2e1f7a10-6f9b-4c1e-9a3b-3b8f2a9d1c44";
  static const medicamento = "8b1d2c3e-5f6a-4b7c-9d8e-1f2a3b4c5d6e";
}

// ---------------------------------------------------------------
// MODELOS DE DATOS QUE MANDA LA PULSERA
// ---------------------------------------------------------------
class VitalesPulsera {
  final double ritmoCardiaco;
  final double oxigenacion;
  final double temperatura;

  VitalesPulsera({
    required this.ritmoCardiaco,
    required this.oxigenacion,
    required this.temperatura,
  });

  factory VitalesPulsera.fromJson(Map<String, dynamic> json) {
    return VitalesPulsera(
      ritmoCardiaco: (json['fc'] ?? 0).toDouble(),
      oxigenacion: (json['spo2'] ?? 0).toDouble(),
      temperatura: (json['temp'] ?? 0).toDouble(),
    );
  }
}

enum TipoAlerta { impactoDetectado, cuentaRegresiva, caidaConfirmada, cancelada, desconocido }

class AlertaPulsera {
  final TipoAlerta tipo;
  final int segundosRestantes;

  AlertaPulsera({required this.tipo, required this.segundosRestantes});

  factory AlertaPulsera.fromJson(Map<String, dynamic> json) {
    final tipoTexto = json['tipo'] ?? '';
    TipoAlerta tipo;
    switch (tipoTexto) {
      case 'impacto_detectado':
        tipo = TipoAlerta.impactoDetectado;
        break;
      case 'cuenta_regresiva':
        tipo = TipoAlerta.cuentaRegresiva;
        break;
      case 'caida_confirmada':
        tipo = TipoAlerta.caidaConfirmada;
        break;
      case 'cancelada':
        tipo = TipoAlerta.cancelada;
        break;
      default:
        tipo = TipoAlerta.desconocido;
    }
    return AlertaPulsera(
      tipo: tipo,
      segundosRestantes: json['segundos'] ?? 0,
    );
  }
}

// ---------------------------------------------------------------
// SERVICIO PRINCIPAL
// ---------------------------------------------------------------
class BleSyncService {
  BluetoothDevice? _dispositivo;
  BluetoothCharacteristic? _charVitales;
  BluetoothCharacteristic? _charAlerta;
  BluetoothCharacteristic? _charHora;
  BluetoothCharacteristic? _charPerfil;
  BluetoothCharacteristic? _charMedicamento;

  final _vitalesController = StreamController<VitalesPulsera>.broadcast();
  final _alertasController = StreamController<AlertaPulsera>.broadcast();
  final _estadoConexionController = StreamController<bool>.broadcast();

  Stream<VitalesPulsera> get vitales => _vitalesController.stream;
  Stream<AlertaPulsera> get alertas => _alertasController.stream;
  Stream<bool> get estadoConexion => _estadoConexionController.stream;

  bool get conectado => _dispositivo != null;

  // ---------------------------------------------------------------
  // Busca y conecta con la pulsera por nombre BLE ("SmartCare-Pulsera")
  // ---------------------------------------------------------------
  Future<bool> conectar({Duration tiempoLimite = const Duration(seconds: 10)}) async {
    try {
      await FlutterBluePlus.startScan(timeout: tiempoLimite);

      BluetoothDevice? encontrado;
      await for (final resultados in FlutterBluePlus.scanResults) {
        for (final r in resultados) {
          if (r.device.platformName == "SmartCare-Pulsera") {
            encontrado = r.device;
            break;
          }
        }
        if (encontrado != null) break;
      }
      await FlutterBluePlus.stopScan();

      if (encontrado == null) {
        _estadoConexionController.add(false);
        return false;
      }

      await encontrado.connect();
      _dispositivo = encontrado;

      encontrado.connectionState.listen((estado) {
        final estaConectado = estado == BluetoothConnectionState.connected;
        _estadoConexionController.add(estaConectado);
        if (!estaConectado) _dispositivo = null;
      });

      await _descubrirCaracteristicas(encontrado);
      _estadoConexionController.add(true);
      return true;
    } catch (e) {
      _estadoConexionController.add(false);
      return false;
    }
  }

  Future<void> _descubrirCaracteristicas(BluetoothDevice dispositivo) async {
    final servicios = await dispositivo.discoverServices();
    final servicio = servicios.firstWhere(
      (s) => s.uuid.toString().toLowerCase() == SmartCareBleUuids.servicio,
    );

    for (final c in servicio.characteristics) {
      final uuid = c.uuid.toString().toLowerCase();
      if (uuid == SmartCareBleUuids.vitales) {
        _charVitales = c;
        await c.setNotifyValue(true);
        c.lastValueStream.listen(_alRecibirVitales);
      } else if (uuid == SmartCareBleUuids.alerta) {
        _charAlerta = c;
        await c.setNotifyValue(true);
        c.lastValueStream.listen(_alRecibirAlerta);
      } else if (uuid == SmartCareBleUuids.hora) {
        _charHora = c;
      } else if (uuid == SmartCareBleUuids.perfil) {
        _charPerfil = c;
      } else if (uuid == SmartCareBleUuids.medicamento) {
        _charMedicamento = c;
      }
    }
  }

  void _alRecibirVitales(List<int> valor) {
    if (valor.isEmpty) return;
    try {
      final texto = utf8.decode(valor);
      final json = jsonDecode(texto) as Map<String, dynamic>;
      _vitalesController.add(VitalesPulsera.fromJson(json));
    } catch (_) {
      // Paquete incompleto o corrupto, se ignora ese ciclo
    }
  }

  void _alRecibirAlerta(List<int> valor) {
    if (valor.isEmpty) return;
    try {
      final texto = utf8.decode(valor);
      final json = jsonDecode(texto) as Map<String, dynamic>;
      _alertasController.add(AlertaPulsera.fromJson(json));
    } catch (_) {
      // Paquete incompleto o corrupto, se ignora ese ciclo
    }
  }

  // ---------------------------------------------------------------
  // ESCRITURAS: app -> pulsera
  // ---------------------------------------------------------------

  /// Sincroniza el reloj de la pulsera con la hora del teléfono.
  Future<void> sincronizarHora() async {
    if (_charHora == null) return;
    final epoch = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    await _charHora!.write(utf8.encode(epoch));
  }

  /// Manda el ID de usuario para que la pulsera genere su QR de "agregar familiar".
  Future<void> enviarIdUsuario(String idUsuario) async {
    if (_charPerfil == null) return;
    await _charPerfil!.write(utf8.encode(idUsuario));
  }

  /// Manda el próximo medicamento a mostrar en la pulsera.
  /// Formato esperado por el firmware: "Nombre dosis|HH:MM"
  Future<void> enviarProximoMedicamento(String nombre, String hora) async {
    if (_charMedicamento == null) return;
    await _charMedicamento!.write(utf8.encode("$nombre|$hora"));
  }

  Future<void> desconectar() async {
    await _dispositivo?.disconnect();
    _dispositivo = null;
  }

  void dispose() {
    _vitalesController.close();
    _alertasController.close();
    _estadoConexionController.close();
  }
}