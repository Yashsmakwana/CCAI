import 'dart:async';
import 'dart:collection';

/// Client-side rate limiter ensuring outbound requests to Tavily API
/// do not exceed [maxRequestsPerMinute] (hard ceiling of 100 RPM).
class TavilyRateLimiter {
  final int maxRequestsPerMinute;
  final Duration windowDuration;
  final Queue<DateTime> _requestTimestamps = Queue<DateTime>();
  Future<void> _queueTail = Future.value();

  TavilyRateLimiter({
    this.maxRequestsPerMinute = 100,
    this.windowDuration = const Duration(seconds: 60),
  });

  /// Executes [computation] within the rate limit guard.
  /// If the limit has been reached for the current rolling window,
  /// execution is throttled and delayed until capacity is freed.
  Future<T> runThrottled<T>(Future<T> Function() computation) async {
    final completer = Completer<T>();

    // Chain operations sequentially to prevent race conditions during rate evaluation
    _queueTail = _queueTail.then((_) async {
      final delayNeeded = _calculateDelayNeeded();
      if (delayNeeded > Duration.zero) {
        await Future.delayed(delayNeeded);
      }

      _cleanExpiredTimestamps();
      _requestTimestamps.add(DateTime.now());

      try {
        final result = await computation();
        completer.complete(result);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });

    return completer.future;
  }

  /// Calculates the required delay before a new request can be executed.
  Duration _calculateDelayNeeded() {
    _cleanExpiredTimestamps();
    if (_requestTimestamps.length < maxRequestsPerMinute) {
      return Duration.zero;
    }

    final oldestInWindow = _requestTimestamps.first;
    final timePassed = DateTime.now().difference(oldestInWindow);
    final remainingWindow = windowDuration - timePassed;

    return remainingWindow > Duration.zero
        ? remainingWindow + const Duration(milliseconds: 50)
        : Duration.zero;
  }

  /// Removes timestamps older than [windowDuration] from the tracking queue.
  void _cleanExpiredTimestamps() {
    final now = DateTime.now();
    while (_requestTimestamps.isNotEmpty) {
      if (now.difference(_requestTimestamps.first) >= windowDuration) {
        _requestTimestamps.removeFirst();
      } else {
        break;
      }
    }
  }

  /// Returns current count of recorded requests in the active window.
  int get activeRequestCount {
    _cleanExpiredTimestamps();
    return _requestTimestamps.length;
  }
}
