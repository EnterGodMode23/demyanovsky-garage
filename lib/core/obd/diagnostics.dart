import 'response_parser.dart';

class MonitorItem {
  const MonitorItem({
    required this.key,
    required this.supported,
    required this.incomplete,
  });
  final String key;
  final bool supported;
  final bool incomplete;

  Map<String, dynamic> toJson() => {
    'key': key,
    'supported': supported,
    'incomplete': incomplete,
  };
}

class MonitorStatus {
  const MonitorStatus({
    required this.milOn,
    required this.dtcCount,
    required this.items,
  });
  final bool milOn;
  final int dtcCount;
  final List<MonitorItem> items;

  Map<String, dynamic> toJson() => {
    'milOn': milOn,
    'dtcCount': dtcCount,
    'items': items.map((e) => e.toJson()).toList(),
  };
}

MonitorStatus? parseMonitorStatus(List<int> frameData) {
  // frameData: bytes after service 0x41, first byte is PID echo 0x01, then A B C D.
  if (frameData.length < 5 || frameData[0] != 0x01) return null;
  final a = frameData[1];
  final b = frameData[2];
  final c = frameData[3];
  final d = frameData[4];
  final items = <MonitorItem>[
    MonitorItem(
      key: 'misfire',
      supported: b & 0x01 != 0,
      incomplete: b & 0x10 != 0,
    ),
    MonitorItem(
      key: 'fuel_system',
      supported: b & 0x02 != 0,
      incomplete: b & 0x20 != 0,
    ),
    MonitorItem(
      key: 'components',
      supported: b & 0x04 != 0,
      incomplete: b & 0x40 != 0,
    ),
    MonitorItem(
      key: 'catalyst',
      supported: c & 0x01 != 0,
      incomplete: d & 0x01 != 0,
    ),
    MonitorItem(
      key: 'heated_catalyst',
      supported: c & 0x02 != 0,
      incomplete: d & 0x02 != 0,
    ),
    MonitorItem(
      key: 'evap',
      supported: c & 0x04 != 0,
      incomplete: d & 0x04 != 0,
    ),
    MonitorItem(
      key: 'secondary_air',
      supported: c & 0x08 != 0,
      incomplete: d & 0x08 != 0,
    ),
    MonitorItem(
      key: 'ac_refrigerant',
      supported: c & 0x10 != 0,
      incomplete: d & 0x10 != 0,
    ),
    MonitorItem(
      key: 'o2_sensor',
      supported: c & 0x20 != 0,
      incomplete: d & 0x20 != 0,
    ),
    MonitorItem(
      key: 'o2_heater',
      supported: c & 0x40 != 0,
      incomplete: d & 0x40 != 0,
    ),
    MonitorItem(
      key: 'egr',
      supported: c & 0x80 != 0,
      incomplete: d & 0x80 != 0,
    ),
  ];
  return MonitorStatus(milOn: a & 0x80 != 0, dtcCount: a & 0x7F, items: items);
}

class DtcReadResult {
  const DtcReadResult({required this.codes, this.error});
  final List<DtcCode> codes;
  final String? error;
  bool get ok => error == null;
}
