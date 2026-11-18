/// Network rules of Modo Aula (docs/protocolo-modo-aula.md §2): students
/// must be on the classroom network, and the teacher is warned when the
/// network seems to block devices from reaching each other.
abstract final class LiveNetwork {
  /// Whether [remote] (a student's IPv4) is on the same network as one of
  /// the teacher's [local] addresses.
  ///
  /// Dart does not expose the netmask, so "same network" is approximated
  /// as: a private address sharing the first two numbers (a /16) with the
  /// teacher. That covers home routers and hotspots (/24, /28) and school
  /// networks up to /16, and rejects anything coming from the internet.
  /// Loopback is the teacher's own device (tests, the desktop dev tool).
  static bool sameNetwork(String remote, List<String> local) {
    final r = _parse(remote);
    if (r == null) return false;
    if (r[0] == 127) return true;
    if (!_isPrivate(r)) return false;
    for (final l in local) {
      final a = _parse(l);
      if (a != null && a[0] == r[0] && a[1] == r[1]) return true;
    }
    return false;
  }

  /// How long the panel waits for a first device before suspecting client
  /// isolation.
  static const Duration isolationGrace = Duration(seconds: 45);

  /// The session has been open for [open], has an address, and no other
  /// device has loaded the page: the network may isolate clients (common
  /// in public and school Wi-Fi), so the panel recommends a hotspot or a
  /// portable router. It is only a suspicion: maybe nobody scanned yet.
  static bool maybeIsolated({
    required Duration open,
    required bool hasAddress,
    required int visitors,
  }) => hasAddress && visitors == 0 && open >= isolationGrace;

  static List<int>? _parse(String ip) {
    // IPv4-mapped IPv6 ("::ffff:192.168.1.5").
    final v4 = ip.startsWith('::ffff:') ? ip.substring(7) : ip;
    final parts = v4.split('.');
    if (parts.length != 4) return null;
    final out = <int>[];
    for (final p in parts) {
      final n = int.tryParse(p);
      if (n == null || n < 0 || n > 255) return null;
      out.add(n);
    }
    return out;
  }

  static bool _isPrivate(List<int> a) =>
      a[0] == 10 ||
      (a[0] == 172 && a[1] >= 16 && a[1] <= 31) ||
      (a[0] == 192 && a[1] == 168) ||
      // Link-local: phones on a network with no DHCP.
      (a[0] == 169 && a[1] == 254);
}
