import 'dart:math' as math;

double fitRemoteScreen(double width, double height, int pixelsX, int pixelsY) {
  if (!width.isFinite || !height.isFinite ||
      width <= 0 || height <= 0 || pixelsX <= 0 || pixelsY <= 0) {
    return 1.0;
  }
  return math.min(width / pixelsX, height / pixelsY);
}
