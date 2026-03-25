import 'dart:async';

class Debouncer {
  Debouncer(this.duration);

  final Duration duration;

  Timer? _timer;
  Future<void> Function()? _pending;

  void run(Future<void> Function() action) {
    _pending = action;
    _timer?.cancel();
    _timer = Timer(duration, () async {
      final next = _pending;
      _pending = null;
      if (next != null) {
        await next();
      }
    });
  }

  Future<void> flush() async {
    _timer?.cancel();
    final next = _pending;
    _pending = null;
    if (next != null) {
      await next();
    }
  }

  void dispose() {
    _timer?.cancel();
    _pending = null;
  }
}
