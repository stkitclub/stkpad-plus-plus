/// Parsed `--goto path:line[:column]` command-line target.
class GotoTarget {
  const GotoTarget({
    required this.path,
    required this.line,
    required this.column,
  });

  /// File path (may be absolute, including a Windows drive letter).
  final String path;

  /// 1-based target line.
  final int line;

  /// 1-based target column (defaults to 1 when omitted).
  final int column;

  @override
  String toString() => '$path:$line:$column';
}

/// Pure parser for the desktop `--goto file:line[:col]` command-line switch.
///
/// Both `--goto <spec>` and `--goto=<spec>` are accepted. The spec is parsed
/// from the right so drive letters and colons inside the path are preserved.
class GotoArgument {
  GotoArgument._();

  static const String flag = '--goto';

  /// Returns the first valid goto target in [args], or `null`.
  static GotoTarget? parse(List<String> args) {
    for (var i = 0; i < args.length; i++) {
      final arg = args[i].trim();
      if (arg == flag) {
        if (i + 1 >= args.length) return null;
        return parseValue(args[i + 1]);
      }
      if (arg.startsWith('$flag=')) {
        return parseValue(arg.substring(flag.length + 1));
      }
    }
    return null;
  }

  /// Parses a single `path:line[:column]` spec, returning `null` when it is
  /// malformed or the line/column is not a positive integer.
  static GotoTarget? parseValue(String raw) {
    var value = raw.trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    if (value.isEmpty) return null;

    var rest = value;
    var idx = rest.lastIndexOf(':');
    if (idx <= 0) return null;
    final last = _positiveInt(rest.substring(idx + 1));
    if (last == null) return null;
    rest = rest.substring(0, idx);

    // If the segment before the last one is also numeric it is the line and
    // the last one is the column.
    final prevIdx = rest.lastIndexOf(':');
    if (prevIdx > 0) {
      final prev = _positiveInt(rest.substring(prevIdx + 1));
      if (prev != null) {
        final path = rest.substring(0, prevIdx);
        if (path.isEmpty) return null;
        return GotoTarget(path: path, line: prev, column: last);
      }
    }
    if (rest.isEmpty || rest.startsWith(':')) return null;
    return GotoTarget(path: rest, line: last, column: 1);
  }

  static int? _positiveInt(String value) {
    if (value.isEmpty || !RegExp(r'^\d+$').hasMatch(value)) return null;
    final parsed = int.tryParse(value);
    if (parsed == null || parsed < 1) return null;
    return parsed;
  }
}
