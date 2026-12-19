import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/feedback_service.dart';
import '../services/sky_share_service.dart';

final feedbackServiceProvider = Provider<FeedbackService>((ref) {
  return FeedbackService();
});

final skyShareServiceProvider = Provider<SkyShareService>((ref) {
  return const SkyShareService();
});
