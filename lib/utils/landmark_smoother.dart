import 'constants.dart';

class LandmarkSmoother {
  final Map<int, double> _smoothedX = {};
  final Map<int, double> _smoothedY = {};
  final double alpha;

  LandmarkSmoother({this.alpha = JumpDetectionConstants.smoothingAlpha});

  void updateLandmark(int id, double x, double y) {
    if (_smoothedX.containsKey(id)) {
      _smoothedX[id] = alpha * x + (1 - alpha) * _smoothedX[id]!;
      _smoothedY[id] = alpha * y + (1 - alpha) * _smoothedY[id]!;
    } else {
      _smoothedX[id] = x;
      _smoothedY[id] = y;
    }
  }

  double? getSmoothedX(int id) => _smoothedX[id];
  double? getSmoothedY(int id) => _smoothedY[id];

  void reset() {
    _smoothedX.clear();
    _smoothedY.clear();
  }
}
