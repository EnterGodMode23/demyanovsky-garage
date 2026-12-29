import 'dart:math' as math;

enum PidStatus { valid, stale, unsupported, unavailable, invalid }

class PidReading {
  const PidReading({
    required this.pid,
    required this.name,
    required this.unit,
    required this.status,
    required this.tsUtcMs,
    required this.source,
    this.value,
    this.monoUs = 0,
    this.rawHex,
    this.rttMs,
    this.error,
  });

  final String pid;
  final String name;
  final String unit;
  final double? value;
  final PidStatus status;
  final int tsUtcMs;
  final int monoUs;
  final String source;
  final String? rawHex;
  final int? rttMs;
  final String? error;

  bool get hasValue => status == PidStatus.valid || status == PidStatus.stale;

  PidReading copyWith({
    PidStatus? status,
    double? value,
    int? tsUtcMs,
    String? error,
  }) => PidReading(
    pid: pid,
    name: name,
    unit: unit,
    status: status ?? this.status,
    value: value ?? this.value,
    tsUtcMs: tsUtcMs ?? this.tsUtcMs,
    monoUs: monoUs,
    source: source,
    rawHex: rawHex,
    rttMs: rttMs,
    error: error ?? this.error,
  );
}

class PidDefinition {
  const PidDefinition({
    required this.pid,
    required this.name,
    required this.unit,
    required this.bytes,
    required this.priority,
    required this.interval,
    required this.decode,
    this.isRangeProbe = false,
  });

  /// Uppercase command, e.g. `010C` or adapter-local `ATRV`.
  final String pid;
  final String name;
  final String unit;
  final int bytes;
  final int priority; // 0 core, 1 important, 2 secondary
  final Duration interval;
  final double? Function(List<int> data)? decode;
  final bool isRangeProbe;

  bool get supportsMultipleEcu => false;

  double? decodeFrame(List<int> frameData) {
    // frameData is payload after the response service byte, starting with PID echo.
    final decode = this.decode;
    if (frameData.isEmpty || decode == null) return null;
    final pidEcho = int.parse(pid.substring(2, 4), radix: 16);
    if (frameData[0] != pidEcho) return null;
    final data = frameData.sublist(1);
    if (data.length < bytes) return null;
    final value = decode(data);
    if (value == null || value.isNaN || value.isInfinite) return null;
    return value;
  }
}

double _u16(List<int> d) => ((d[0] << 8) | d[1]).toDouble();
double _s16SignedPercent(int a) => ((a - 128) * 100) / 128;

class PidRegistry {
  static const rpm = PidDefinition(
    pid: '010C',
    name: 'RPM',
    unit: 'об/мин',
    bytes: 2,
    priority: 0,
    interval: Duration(milliseconds: 500),
    decode: _rpm,
  );
  static double? _rpm(List<int> d) => _u16(d) / 4;

  static const speed = PidDefinition(
    pid: '010D',
    name: 'Speed',
    unit: 'км/ч',
    bytes: 1,
    priority: 0,
    interval: Duration(milliseconds: 500),
    decode: _byte,
  );
  static double? _byte(List<int> d) => d[0].toDouble();

  static const coolant = PidDefinition(
    pid: '0105',
    name: 'Coolant',
    unit: '°C',
    bytes: 1,
    priority: 0,
    interval: Duration(seconds: 5),
    decode: _temp,
  );
  static double? _temp(List<int> d) => d[0] - 40.0;

  static const voltage = PidDefinition(
    pid: '0142',
    name: 'Module voltage',
    unit: 'В',
    bytes: 2,
    priority: 0,
    interval: Duration(seconds: 5),
    decode: _moduleVoltage,
  );
  static double? _moduleVoltage(List<int> d) => _u16(d) / 1000.0;

  static const adapterVoltage = PidDefinition(
    pid: 'ATRV',
    name: 'Adapter voltage',
    unit: 'В',
    bytes: 0,
    priority: 1,
    interval: Duration(seconds: 5),
    decode: null,
  );

  static const load = PidDefinition(
    pid: '0104',
    name: 'Engine load',
    unit: '%',
    bytes: 1,
    priority: 1,
    interval: Duration(seconds: 1),
    decode: _percent255,
  );
  static double? _percent255(List<int> d) => d[0] * 100 / 255;

  static const maf = PidDefinition(
    pid: '0110',
    name: 'MAF',
    unit: 'г/с',
    bytes: 2,
    priority: 1,
    interval: Duration(seconds: 1),
    decode: _maf,
  );
  static double? _maf(List<int> d) => _u16(d) / 100.0;

  static const throttle = PidDefinition(
    pid: '0111',
    name: 'Throttle',
    unit: '%',
    bytes: 1,
    priority: 1,
    interval: Duration(milliseconds: 1500),
    decode: _percent255,
  );

  static const intake = PidDefinition(
    pid: '010F',
    name: 'Intake air',
    unit: '°C',
    bytes: 1,
    priority: 1,
    interval: Duration(seconds: 5),
    decode: _temp,
  );

  static const timing = PidDefinition(
    pid: '010E',
    name: 'Timing advance',
    unit: '°',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 5),
    decode: _timing,
  );
  static double? _timing(List<int> d) => d[0] / 2 - 64;

  static const stftB1 = PidDefinition(
    pid: '0106',
    name: 'STFT B1',
    unit: '%',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 3),
    decode: _trim,
  );
  static const ltftB1 = PidDefinition(
    pid: '0107',
    name: 'LTFT B1',
    unit: '%',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 5),
    decode: _trim,
  );
  static const stftB2 = PidDefinition(
    pid: '0108',
    name: 'STFT B2',
    unit: '%',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 3),
    decode: _trim,
  );
  static const ltftB2 = PidDefinition(
    pid: '0109',
    name: 'LTFT B2',
    unit: '%',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 5),
    decode: _trim,
  );
  static double? _trim(List<int> d) => _s16SignedPercent(d[0]);

  static const map = PidDefinition(
    pid: '010B',
    name: 'MAP',
    unit: 'кПа',
    bytes: 1,
    priority: 1,
    interval: Duration(seconds: 2),
    decode: _byte,
  );
  static const fuelLevel = PidDefinition(
    pid: '012F',
    name: 'Fuel level',
    unit: '%',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 10),
    decode: _percent255,
  );
  static const fuelRate = PidDefinition(
    pid: '015E',
    name: 'Fuel rate',
    unit: 'л/ч',
    bytes: 2,
    priority: 2,
    interval: Duration(seconds: 2),
    decode: _fuelRate,
  );
  static double? _fuelRate(List<int> d) => _u16(d) / 20.0;
  static const ambient = PidDefinition(
    pid: '0146',
    name: 'Ambient air',
    unit: '°C',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 10),
    decode: _temp,
  );
  static const oilTemp = PidDefinition(
    pid: '015C',
    name: 'Oil temperature',
    unit: '°C',
    bytes: 1,
    priority: 2,
    interval: Duration(seconds: 10),
    decode: _temp,
  );

  static const rangeProbes = <String>['0100', '0120', '0140', '0160'];

  /// Subset of metrics queried as mode 02 freeze frame 0.
  static const freezeFramePids = <PidDefinition>[
    load,
    coolant,
    rpm,
    speed,
    timing,
    maf,
    throttle,
    voltage,
    ambient,
    oilTemp,
  ];

  /// Metrics only; 0101/0103/0100 etc. are handled as diagnostics/probes.
  static const metrics = <PidDefinition>[
    rpm,
    speed,
    coolant,
    voltage,
    adapterVoltage,
    load,
    maf,
    throttle,
    intake,
    timing,
    stftB1,
    ltftB1,
    stftB2,
    ltftB2,
    map,
    fuelLevel,
    fuelRate,
    ambient,
    oilTemp,
  ];

  static PidDefinition? byPid(String pid) {
    for (final p in metrics) {
      if (p.pid == pid) return p;
    }
    return null;
  }

  static const Map<String, String> namesRu = {
    '010C': 'Обороты',
    '010D': 'Скорость OBD',
    '0105': 'ОЖ',
    '0142': 'Напряжение ЭБУ',
    'ATRV': 'Напряжение на адаптере',
    '0104': 'Нагрузка',
    '0110': 'MAF',
    '0111': 'Дроссель',
    '010F': 'Температура впуска',
    '010E': 'Угол зажигания',
    '0106': 'STFT B1',
    '0107': 'LTFT B1',
    '0108': 'STFT B2',
    '0109': 'LTFT B2',
    '010B': 'MAP',
    '012F': 'Уровень топлива',
    '015E': 'Расход топлива',
    '0146': 'Температура воздуха',
    '015C': 'Температура масла',
    '0101': 'Статус мониторов',
  };

  static const Map<String, String> namesEn = {
    '010C': 'RPM',
    '010D': 'OBD speed',
    '0105': 'Coolant',
    '0142': 'Module voltage',
    '0104': 'Engine load',
    '0110': 'MAF',
    '0111': 'Throttle',
    '010F': 'Intake air',
    '010E': 'Timing advance',
    '0106': 'STFT B1',
    '0107': 'LTFT B1',
    '0108': 'STFT B2',
    '0109': 'LTFT B2',
    '010B': 'MAP',
    '012F': 'Fuel level',
    '015E': 'Fuel rate',
    '0146': 'Ambient air',
    '015C': 'Oil temperature',
    '0101': 'Monitor status',
  };
}

/// Decodes a 4-byte supported-PID bitmask (mode 01 PIDs 00/20/40/60).
Set<int> parseSupportedPids(List<int> frameData, int rangeBase) {
  // frameData: payload after 0x41, e.g. [00, BE, 3F, A8, 13].
  if (frameData.length < 5 || frameData[0] != (rangeBase & 0xFF)) return {};
  final bytes = frameData.sublist(1, 5);
  final result = <int>{};
  for (var bit = 0; bit < 32; bit++) {
    final byte = bytes[bit ~/ 8];
    if (byte & (1 << (7 - (bit % 8))) != 0) {
      result.add(rangeBase + bit + 1);
    }
  }
  return result;
}

/// Builds the 4 payload bytes following PID echo for a supported-PID range.
List<int> buildSupportedPidMask(Iterable<int> supportedPids, int rangeBase) {
  final bytes = [0, 0, 0, 0];
  for (final pid in supportedPids) {
    final offset = pid - rangeBase;
    if (offset < 1 || offset > 32) continue;
    final bit = offset - 1;
    bytes[bit ~/ 8] |= 1 << (7 - (bit % 8));
  }
  return bytes;
}

double? estimateFuelLphFromMaf(
  double mafGps, {
  double afr = 14.7,
  double petrolDensityKgL = 0.745,
}) {
  if (mafGps <= 0) return null;
  final airGps = mafGps;
  final fuelKgS = airGps / afr;
  return fuelKgS / petrolDensityKgL * 3600;
}

double? estimatePowerHpFromMaf(double mafGps) {
  // Very rough derived estimate, shown only with an explicit "estimate" label.
  if (mafGps <= 0) return null;
  final hp = mafGps / 0.8;
  return math.min(hp, 1000);
}
