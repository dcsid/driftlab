import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../driftlab.dart';

final driftLabProvider = ChangeNotifierProvider<DriftLab>((ref) {
  return DriftLab.instance;
});
