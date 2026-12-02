/// Konfiguration des Servers (BUILD-012, JOB-024, ADR-0010).
///
/// Alles, was ein Betreiber ändern will, steht hier – nicht verstreut als
/// globale Konstanten. Tests bauen eine eigene Konfiguration (z. B. mit kurzen
/// Zeitlimits), ohne Umgebungsvariablen zu setzen.
library;

import 'dart:io';

final class ServerConfig {
  /// Wurzel von `gcw_core`; Asset-Pfade sind relativ dazu. Variable `GCW_ASSET_ROOT`.
  final String assetRoot;

  /// Höchstens so viele Jobs gleichzeitig; der nächste bekommt 429.
  final int maxConcurrentJobs;

  /// Wie lange ein beendeter Job abrufbar bleibt.
  final Duration jobTtl;

  /// Zeitlimit für kurze Tools (504) und für Jobs (`failed` + `limit`).
  final Duration syncTimeout;
  final Duration jobTimeout;

  /// Adresse, an die der Server bindet. Standard nur lokal (BUILD-014:
  /// nicht öffentlich betreiben).
  final String host;

  /// Protokollstufe (`info`, `warn`, `error`); im Prototyp ohne Wirkung.
  final String logLevel;

  const ServerConfig({
    this.host = '127.0.0.1',
    this.logLevel = 'info',
    this.assetRoot = 'packages/gcw_core',
    this.maxConcurrentJobs = 2,
    this.jobTtl = const Duration(minutes: 10),
    this.syncTimeout = const Duration(seconds: 10),
    this.jobTimeout = const Duration(minutes: 10), // JOB-026: 600000 ms
  });

  /// Liest die Werte aus Umgebungsvariablen; fehlende behalten den Standard.
  /// `factory`-Konstruktor: Er darf rechnen, bevor er ein Objekt zurückgibt.
  ///
  /// Variablen nach BUILD-013: `HOST`, `PORT` (in `bin/server.dart`),
  /// `GCW_TIMEOUT_MS` (kurze Tools), `GCW_ASSET_ROOT`, `GCW_JOB_MAX`,
  /// `GCW_JOB_TTL_MS`, `GCW_JOB_TIMEOUT_MS` (JOB-026).
  /// `GCW_LOG_LEVEL` wird gelesen, der Prototyp protokolliert aber nichts.
  factory ServerConfig.fromEnvironment([Map<String, String>? environment]) {
    final env = environment ?? Platform.environment;
    const defaults = ServerConfig();
    final timeout = int.tryParse(env['GCW_TIMEOUT_MS'] ?? '');
    final jobTtl = int.tryParse(env['GCW_JOB_TTL_MS'] ?? '');
    final jobTimeout = int.tryParse(env['GCW_JOB_TIMEOUT_MS'] ?? '');
    return ServerConfig(
      host: env['HOST'] ?? defaults.host,
      assetRoot: env['GCW_ASSET_ROOT'] ?? defaults.assetRoot,
      maxConcurrentJobs:
          int.tryParse(env['GCW_JOB_MAX'] ?? '') ?? defaults.maxConcurrentJobs,
      syncTimeout: timeout == null
          ? defaults.syncTimeout
          : Duration(milliseconds: timeout),
      logLevel: env['GCW_LOG_LEVEL'] ?? defaults.logLevel,
      jobTtl: jobTtl == null ? defaults.jobTtl : Duration(milliseconds: jobTtl),
      jobTimeout: jobTimeout == null
          ? defaults.jobTimeout
          : Duration(milliseconds: jobTimeout),
    );
  }
}
