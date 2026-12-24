/// Shared session clock. [nowMonoUs] is monotonic within one app process;
/// UTC timestamps are for history and cross-source alignment.
class AppClock {
  AppClock() : _stopwatch = Stopwatch()..start();
  final Stopwatch _stopwatch;

  int nowMonoUs() => _stopwatch.elapsedMicroseconds;
  int nowUtcMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
  DateTime nowUtc() => DateTime.now().toUtc();
}
