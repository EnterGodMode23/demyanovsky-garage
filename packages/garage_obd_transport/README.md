# garage_obd_transport

Локальный Flutter-плагин для Classic Bluetooth RFCOMM (SPP) адаптеров ELM327 и тестового `MockObdTransport`.

## API

- `ObdTransport` — `listBondedDevices()`, `connect(address)`, `write(bytes)`, `read(timeout:)`, `disconnect()`, `events` (статус соединения).
- `MockObdTransport` — настраиваемые `chunkSize`, `latency`, `responder`, `bondedDevices`, `bluetoothEnabled`; умеет имитировать обрыв (`simulateRemoteDisconnect`) и не отвечать (таймаут). Используется только в unit-тестах и явном demo-режиме.
- `BondedObdDevice`, `TransportException`, `ObdReadResult`.

## Android

- Pigeon-контракт: `pigeon/obd_transport.dart` (suspend-методы).
- Kotlin: `android/src/main/kotlin/dev/demyanovsky/garage_obd_transport/`. RFCOMM UUID `00001101-0000-1000-8000-00805F9B34FB`, блокирующий I/O на `Dispatchers.IO`, ограниченная очередь чтения, таймауты и закрытие сокета при отмене/разрыве. Только Classic SPP: без BLE, Wi-Fi, USB и без `BLUETOOTH_SCAN`.
- Требуемые разрешения объявляет приложение-потребитель (`BLUETOOTH_CONNECT` на Android 12+, `BLUETOOTH`/`BLUETOOTH_ADMIN` до 12).

## Проверка

```powershell
cd packages/garage_obd_transport
flutter test
# Kotlin unit tests run through the app project's Gradle wrapper:
cd ../../android
.\gradlew.bat :garage_obd_transport:testDebugUnitTest
```

Физическая совместимость с конкретным ELM327 `OBDII` v2.1 и UUID SPP проверяется только на реальном автомобиле/адаптере (в этом репозитории не подтверждена).
