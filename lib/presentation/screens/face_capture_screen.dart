import 'dart:io' show Platform;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// Screen that opens front camera preview to detect face alignment,
/// image sharpness, and ambient light levels, restricting captures to valid frames.
class FaceCaptureScreen extends StatefulWidget {
  const FaceCaptureScreen({super.key});

  static const routeName = '/face-capture';

  @override
  State<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends State<FaceCaptureScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  FaceDetector? _faceDetector;
  bool _isCameraInitialized = false;
  bool _isProcessingFrame = false;

  // Real-time Validations
  int _faceCount = 0;
  bool _isBlurry = false;
  double _sharpnessScore = 0.0;
  String _lightingStatus = 'Cukup'; // 'Terlalu Gelap' or 'Cukup'
  double _luminanceScore = 0.0;

  // Simulator for Web/Edge browser testing
  bool _isSimulatorMode = false;
  bool _simulatedFace = true;
  bool _simulatedSharp = true;
  bool _simulatedLight = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCameraAndDetector();
  }

  Future<void> _initializeCameraAndDetector() async {
    // 1. Initialize ML Kit Face Detector (only if not on Web)
    if (!kIsWeb) {
      _faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          enableClassification: false,
          enableTracking: false,
          performanceMode: FaceDetectorMode.fast,
        ),
      );
    } else {
      _isSimulatorMode = true;
      _faceCount = 1;
      _isBlurry = false;
      _lightingStatus = 'Cukup';
    }

    // 2. Fetch cameras and initialize CameraController (Front Camera)
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: kIsWeb
            ? ImageFormatGroup.jpeg
            : Platform.isAndroid
                ? ImageFormatGroup.yuv420
                : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
      });

      // 3. Start streaming camera frames for mobile live validation
      if (!kIsWeb) {
        _cameraController!.startImageStream((CameraImage image) {
          if (_isProcessingFrame) return;
          _isProcessingFrame = true;
          _processCameraImage(image);
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  /// Runs real-time calculations on the camera feed
  Future<void> _processCameraImage(CameraImage image) async {
    try {
      // A. Sharpness / Blur Detection (Tenengrad Gradient Variance)
      final sharpness = _calculateGradientSharpness(image);

      // B. Ambient Light Detection (Average Y-plane Luminance)
      final luminance = _calculateAverageLuminance(image);

      // C. Face Detection using ML Kit
      final inputImage = _inputImageFromCameraImage(image);
      int faceCount = 0;
      if (inputImage != null && _faceDetector != null) {
        final faces = await _faceDetector!.processImage(inputImage);
        faceCount = faces.length;
      }

      if (mounted) {
        setState(() {
          _faceCount = faceCount;
          _sharpnessScore = sharpness;
          _isBlurry = sharpness < 120.0; // Threshold of 120 for sharpness
          _luminanceScore = luminance;
          _lightingStatus = luminance < 55.0 ? 'Terlalu Gelap' : 'Cukup';
        });
      }
    } catch (e) {
      debugPrint('Error processing camera frame: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Maps [CameraImage] to [InputImage] format required by Google ML Kit.
  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_cameraController == null) return null;

    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;
    
    InputImageRotation? rotation;
    if (Platform.isAndroid) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    if (image.planes.isEmpty) return null;
    
    // Combine YUV planes for Android YUV_420_888 or iOS BGRA/RGBA
    final bytes = _concatenatePlanes(image.planes);

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final allBytes = BytesBuilder();
    for (final plane in planes) {
      allBytes.add(plane.bytes);
    }
    return allBytes.takeBytes();
  }

  /// Calculates Tenengrad Gradient Variance over the central region of the image.
  /// Higher values mean more sharp transitions (less blur).
  double _calculateGradientSharpness(CameraImage image) {
    final plane = image.planes[0]; // Grayscale/Luminance Y plane
    final bytes = plane.bytes;
    final int width = image.width;
    final int height = image.height;
    final int bytesPerRow = plane.bytesPerRow;

    // Focus on the middle third of the image
    final int startRow = height ~/ 3;
    final int endRow = (2 * height) ~/ 3;
    final int startCol = width ~/ 3;
    final int endCol = (2 * width) ~/ 3;

    double sumSqDiff = 0.0;
    int count = 0;

    for (int y = startRow; y < endRow; y += 4) {
      final int rowOffset = y * bytesPerRow;
      final int nextRowOffset = (y + 1) * bytesPerRow;

      for (int x = startCol; x < endCol; x += 4) {
        final int index = rowOffset + x;
        final int indexRight = rowOffset + (x + 1);
        final int indexDown = nextRowOffset + x;

        if (indexRight < bytes.length && indexDown < bytes.length) {
          final int current = bytes[index];
          final int right = bytes[indexRight];
          final int down = bytes[indexDown];

          final int gradX = right - current;
          final int gradY = down - current;

          sumSqDiff += (gradX * gradX + gradY * gradY);
          count++;
        }
      }
    }

    if (count == 0) return 0.0;
    return sumSqDiff / count;
  }

  /// Computes average brightness (luminance) over the center half of the frame.
  double _calculateAverageLuminance(CameraImage image) {
    final plane = image.planes[0]; // Y plane
    final bytes = plane.bytes;
    final int width = image.width;
    final int height = image.height;
    final int bytesPerRow = plane.bytesPerRow;

    // Focus on middle center half
    final int startRow = height ~/ 4;
    final int endRow = (3 * height) ~/ 4;
    final int startCol = width ~/ 4;
    final int endCol = (3 * width) ~/ 4;

    int sum = 0;
    int count = 0;

    for (int y = startRow; y < endRow; y += 8) {
      final int rowOffset = y * bytesPerRow;
      for (int x = startCol; x < endCol; x += 8) {
        final int index = rowOffset + x;
        if (index < bytes.length) {
          sum += bytes[index];
          count++;
        }
      }
    }

    if (count == 0) return 0.0;
    return sum / count;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCameraAndDetector();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _faceDetector?.close();
    super.dispose();
  }

  /// Capture image if validations pass, return path to parent screen.
  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    try {
      // Capture frame
      final XFile file = await _cameraController!.takePicture();
      if (mounted) {
        Navigator.of(context).pop(file.path);
      }
    } catch (e) {
      debugPrint('Error capturing photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWebMobileMode = _isSimulatorMode;

    // Validation checks
    final bool hasValidFace = isWebMobileMode ? _simulatedFace : (_faceCount == 1);
    final bool isSharp = isWebMobileMode ? _simulatedSharp : !_isBlurry;
    final bool hasGoodLight = isWebMobileMode ? _simulatedLight : (_lightingStatus == 'Cukup');
    final bool allValidationsPassed = hasValidFace && isSharp && hasGoodLight;

    // Theme Colors
    const Color deepNavy = Color(0xFF0B1D3A);
    const Color safetyOrange = Color(0xFFFF6B35);
    const Color charcoal = Color(0xFF1E2A38);
    const Color successGreen = Color(0xFF00C853);

    return Scaffold(
      backgroundColor: deepNavy,
      appBar: AppBar(
        backgroundColor: deepNavy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'VERIFIKASI WAJAH',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: _isCameraInitialized
          ? Stack(
              children: [
                // 1. Camera Preview
                Positioned.fill(
                  child: AspectRatio(
                    aspectRatio: _cameraController!.value.aspectRatio,
                    child: CameraPreview(_cameraController!),
                  ),
                ),

                // 2. Oval Cutout Overlay
                Positioned.fill(
                  child: CustomPaint(
                    painter: OvalOverlayPainter(
                      borderColor: allValidationsPassed ? successGreen : safetyOrange,
                    ),
                  ),
                ),

                // 3. UI Overlay Panels & Controls
                Positioned.fill(
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Web Simulator Indicator (if running on web)
                        if (_isSimulatorMode)
                          Container(
                            color: safetyOrange.withOpacity(0.9),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.computer, color: Colors.white, size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'Web Simulator Mode',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        _simulatedFace ? Icons.face : Icons.face_retouching_off,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      tooltip: 'Simulate Face',
                                      onPressed: () => setState(() => _simulatedFace = !_simulatedFace),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        _simulatedSharp ? Icons.photo_filter : Icons.blur_on,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      tooltip: 'Simulate Sharpness',
                                      onPressed: () => setState(() => _simulatedSharp = !_simulatedSharp),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        _simulatedLight ? Icons.lightbulb : Icons.lightbulb_outline,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      tooltip: 'Simulate Lighting',
                                      onPressed: () => setState(() => _simulatedLight = !_simulatedLight),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        else
                          const SizedBox.shrink(),

                        // Top Instruction Card
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: deepNavy.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: safetyOrange.withOpacity(0.4), width: 1.5),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: const Row(
                              children: [
                                Icon(Icons.info_outline, color: safetyOrange, size: 24),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Posisikan wajah Anda tepat di dalam bingkai oval. Pastikan pencahayaan cukup dan wajah tidak kabur.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Bottom Control Panel
                        Container(
                          decoration: BoxDecoration(
                            color: deepNavy.withOpacity(0.95),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 10,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Real-time Validations Checklist
                              _buildValidationRow(
                                label: 'Deteksi Wajah Karyawan',
                                status: hasValidFace,
                                subtitle: _isSimulatorMode
                                    ? (_simulatedFace ? 'Wajah Terdeteksi (1)' : 'Wajah Tidak Terdeteksi (0)')
                                    : 'Terdeteksi: $_faceCount wajah (Harus 1)',
                              ),
                              const SizedBox(height: 12),
                              _buildValidationRow(
                                label: 'Ketajaman Gambar (Sharpness)',
                                status: isSharp,
                                subtitle: _isSimulatorMode
                                    ? (_simulatedSharp ? 'Fokus Cukup' : 'Kamera Buram / Blurry')
                                    : 'Skor Ketajaman: ${_sharpnessScore.toStringAsFixed(0)} (Min: 120)',
                              ),
                              const SizedBox(height: 12),
                              _buildValidationRow(
                                label: 'Kondisi Cahaya (Lighting)',
                                status: hasGoodLight,
                                subtitle: _isSimulatorMode
                                    ? (_simulatedLight ? 'Cahaya Cukup' : 'Terlalu Gelap')
                                    : 'Status: $_lightingStatus (Luminance: ${_luminanceScore.toStringAsFixed(0)})',
                              ),
                              const SizedBox(height: 24),

                              // Capture Action Button
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: safetyOrange,
                                  disabledBackgroundColor: charcoal,
                                  foregroundColor: Colors.white,
                                  disabledForegroundColor: Colors.white38,
                                  elevation: allValidationsPassed ? 6 : 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: allValidationsPassed ? Colors.transparent : Colors.white12,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 18),
                                  minimumSize: const Size.fromHeight(56),
                                ),
                                onPressed: allValidationsPassed ? _captureImage : null,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      allValidationsPassed ? Icons.camera_alt : Icons.lock_outline,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    const Text(
                                      'VERIFIKASI & AMBIL FOTO',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: safetyOrange,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Menyalakan Kamera...',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                ],
              ),
            ),
    );
  }

  Widget _buildValidationRow({
    required String label,
    required bool status,
    required String subtitle,
  }) {
    const Color successGreen = Color(0xFF00C853);
    const Color safetyOrange = Color(0xFFFF6B35);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status ? successGreen.withOpacity(0.2) : safetyOrange.withOpacity(0.2),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: status ? successGreen.withOpacity(0.15) : safetyOrange.withOpacity(0.15),
            child: Icon(
              status ? Icons.check : Icons.warning_amber_rounded,
              color: status ? successGreen : safetyOrange,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter to draw an oval mask overlay on top of camera preview
class OvalOverlayPainter extends CustomPainter {
  final Color borderColor;

  OvalOverlayPainter({required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paintMask = Paint()
      ..color = const Color(0xFF0B1D3A).withOpacity(0.65)
      ..style = PaintingStyle.fill;

    final paintBorder = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    // Define oval dimensions in the center
    final double ovalWidth = size.width * 0.70;
    final double ovalHeight = size.height * 0.40;
    final double ovalLeft = (size.width - ovalWidth) / 2;
    final double ovalTop = (size.height - ovalHeight) / 2.3; // slightly elevated center

    final Rect ovalRect = Rect.fromLTWH(ovalLeft, ovalTop, ovalWidth, ovalHeight);

    // Create paths for clipping/masking
    final Path backgroundPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final Path ovalPath = Path()..addOval(ovalRect);

    // Subtract oval path from background to create cutout
    final Path maskPath = Path.combine(PathOperation.difference, backgroundPath, ovalPath);

    // Draw dark semi-transparent mask
    canvas.drawPath(maskPath, paintMask);

    // Draw safety orange/success green border around the cutout
    canvas.drawPath(ovalPath, paintBorder);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
