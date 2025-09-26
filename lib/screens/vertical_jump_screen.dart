import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import '../services/pose_detector_service.dart';
import '../widgets/skeleton_painter.dart';
import '../widgets/jump_counter_display.dart';
import '../widgets/visibility_warning.dart';
import '../utils/jump_detector.dart';
import '../models/pose_landmark.dart';

class VerticalJumpScreen extends StatefulWidget {
  const VerticalJumpScreen({Key? key}) : super(key: key);

  @override
  State<VerticalJumpScreen> createState() => _VerticalJumpScreenState();
}

class _VerticalJumpScreenState extends State<VerticalJumpScreen> {
  CameraController? _cameraController;
  PoseDetectorService? _poseDetector;
  JumpDetector? _jumpDetector;
  
  bool _isInitialized = false;
  bool _isProcessing = false;
  bool _isCalibrating = true;
  
  List<PoseLandmark> _currentLandmarks = [];
  int _jumpCount = 0;
  List<String> _missingKeypoints = [];

  @override
  void initState() {
    super.initState();
    // Set to fullscreen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Lock to portrait
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('No cameras available');
        return;
      }

      // Use front camera for better user experience
      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420, // Important for ML Kit
      );

      await _cameraController!.initialize();
      await _cameraController!.lockCaptureOrientation(DeviceOrientation.portraitUp);

      _poseDetector = PoseDetectorService();
      await _poseDetector!.initialize();

      _jumpDetector = JumpDetector();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        // Start calibration
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _isCalibrating = false;
            });
          }
        });

        // Start processing frames
        _cameraController!.startImageStream(_processImage);
      }
    } catch (e) {
      _showError('Failed to initialize camera: $e');
    }
  }

  void _processImage(CameraImage image) async {
    if (_isProcessing || !mounted) return;

    _isProcessing = true;

    try {
      // Get pose landmarks from ML Kit
      final landmarks = await _poseDetector!.detectPose(image);
      
      if (landmarks != null && landmarks.isNotEmpty && !_isCalibrating) {
        // Process landmarks for jump detection
        final state = _jumpDetector!.processFrame(landmarks);
        
        if (mounted) {
          setState(() {
            _currentLandmarks = landmarks;
            _jumpCount = state.jumpCount;
            _missingKeypoints = _jumpDetector!.missingKeypoints;
          });
        }
      } else if (landmarks == null || landmarks.isEmpty) {
        if (mounted) {
          setState(() {
            _currentLandmarks = [];
            _missingKeypoints = ['No person detected'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error processing image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isInitialized
          ? Stack(
              fit: StackFit.expand,
              children: [
                // Fullscreen camera preview
                Transform.scale(
                  scale: _calculateScale(context),
                  child: Center(
                    child: CameraPreview(_cameraController!),
                  ),
                ),
                
                // Skeleton overlay
                if (_currentLandmarks.isNotEmpty)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: SkeletonPainter(
                        landmarks: _currentLandmarks,
                        imageSize: Size(
                          _cameraController!.value.previewSize!.width,
                          _cameraController!.value.previewSize!.height,
                        ),
                      ),
                    ),
                  ),
                
                // Top bar with back button
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 10,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                
                // Jump counter
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  right: 20,
                  child: JumpCounterDisplay(count: _jumpCount),
                ),
                
                // Visibility warning
                if (_missingKeypoints.isNotEmpty)
                  Positioned(
                    bottom: 100,
                    left: 0,
                    right: 0,
                    child: VisibilityWarning(
                      missingKeypoints: _missingKeypoints,
                    ),
                  ),
                
                // Calibration message
                if (_isCalibrating)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 20),
                          Text(
                            'Calibrating...\nPlease stand still',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
    );
  }

  double _calculateScale(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final previewSize = _cameraController!.value.previewSize!;
    
    // For front camera in portrait mode, preview dimensions are swapped
    final previewAspectRatio = previewSize.width / previewSize.height;
    final screenAspectRatio = size.width / size.height;
    
    // Scale to fill screen
    if (screenAspectRatio > previewAspectRatio) {
      // Screen is wider, scale by width
      return screenAspectRatio / previewAspectRatio;
    } else {
      // Screen is taller, scale by height
      return 1.0;
    }
  }

  @override
  void dispose() {
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    // Restore orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _poseDetector?.dispose();
    _jumpDetector?.reset();
    super.dispose();
  }
}
