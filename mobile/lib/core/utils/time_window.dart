/// Whether [now] falls inside the window from [start] to [end], inclusive.
///
/// A missing bound is open: no start means "already started", no end means
/// "never ends". Instants are compared, not wall-clock fields, so a window
/// written in UTC and a device clock in IST agree.
bool isWithinWindow(DateTime now, {DateTime? start, DateTime? end}) {
  if (start != null && now.isBefore(start)) return false;
  if (end != null && now.isAfter(end)) return false;
  return true;
}
