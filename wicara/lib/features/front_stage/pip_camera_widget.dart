import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';

class PipCameraWidget extends StatefulWidget {
  final bool visible;
  final VoidCallback? onToggle;
  final double width;
  final double height;

  const PipCameraWidget({
    super.key,
    required this.visible,
    this.onToggle,
    this.width = 120,
    this.height = 160,
  });

  @override
  State<PipCameraWidget> createState() => PipCameraWidgetState();
}

class PipCameraWidgetState extends State<PipCameraWidget> {
  CameraController? _controller;
  bool _initializing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.visible) _initCamera();
  }

  @override
  void didUpdateWidget(covariant PipCameraWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && _controller == null) {
      _initCamera();
    } else if (!widget.visible && _controller != null) {
      _disposeCamera();
    }
  }

  Future<void> _initCamera() async {
    if (_initializing) return;
    _initializing = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _error = 'Kamera tidak ditemukan');
        return;
      }
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        front,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Gagal: ${e.toString().split(':').first}');
    } finally {
      _initializing = false;
    }
  }

  Future<void> _disposeCamera() async {
    final c = _controller;
    _controller = null;
    await c?.dispose();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _disposeCamera();
    super.dispose();
  }

  Future<void> disposeCamera() => _disposeCamera();

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) {
      return GestureDetector(
        onTap: widget.onToggle,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.85),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: AppColors.text.withOpacity(0.2)),
          ),
          child: const Icon(Icons.camera_alt, color: AppColors.text, size: 26),
        ),
      );
    }

    return GestureDetector(
      onTap: widget.onToggle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.secondary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.text.withOpacity(0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _buildPreview(),
            ),
          ),
          const SizedBox(height: 4),
          Text('Lihat mulutmu!', style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ),
      );
    }
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      );
    }
    return CameraPreview(c);
  }
}
