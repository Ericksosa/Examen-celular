import 'package:flutter/widgets.dart';

/// No camera reader on web.
class JoinCamera extends StatelessWidget {
  const JoinCamera({super.key, required this.onFound});

  final ValueChanged<String> onFound;

  static const bool available = false;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
