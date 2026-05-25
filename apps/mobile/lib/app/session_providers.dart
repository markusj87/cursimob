import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bumped on logout or 401 to refresh session-dependent providers.
final sessionEpochProvider = StateProvider<int>((ref) => 0);
