import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read the current time through this so tests can fix it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
