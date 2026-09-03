import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ReelPlayerModal extends StatefulWidget {
  final String videoUrl;
  final String title;
  final String category;

  const ReelPlayerModal({
    super.key,
    required this.videoUrl,
    required this.title,
    required this.category,
  });

  @override
  State<ReelPlayerModal> createState() => _ReelPlayerModalState();
}

class _ReelPlayerModalState extends State<ReelPlayerModal> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isLoading = true;

  String get _resolvedUrl {
    final url = widget.videoUrl.trim();
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('/data/') || url.startsWith('file://')) return url;
    return 'https://beautyleap.onrender.com${url.startsWith('/') ? url : '/$url'}';
  }

  @override
  void initState() {
    super.initState();
    _initVideoPlayer();
  }

  Future<void> _initVideoPlayer() async {
    final targetUrl = _resolvedUrl;
    if (targetUrl.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      VideoPlayerController controller;
      final file = File(targetUrl);
      if (file.existsSync()) {
        controller = VideoPlayerController.file(file);
      } else {
        final uri = Uri.parse(targetUrl);
        controller = VideoPlayerController.networkUrl(uri);
      }

      await controller.initialize();
      controller.setLooping(true);
      await controller.play();

      if (mounted) {
        setState(() {
          _controller = controller;
          _isInitialized = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      // If video player fails (e.g. static image file), fallback to image view safely
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.85,
          color: Colors.black,
          child: Stack(
            children: [
              // 1. VIDEO / IMAGE CONTENT DISPLAY
              Positioned.fill(
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Color(0xFFA855F7)),
                            SizedBox(height: 12),
                            Text(
                              'Loading Reel...',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _isInitialized
                    ? GestureDetector(
                        onTap: _togglePlayPause,
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: _controller!.value.aspectRatio > 0
                                ? _controller!.value.aspectRatio
                                : 9 / 16,
                            child: VideoPlayer(_controller!),
                          ),
                        ),
                      )
                    : _buildImageViewFallback(),
              ),

              // 2. PLAY / PAUSE CENTER OVERLAY ICON (Only for Video)
              if (_isInitialized && !_controller!.value.isPlaying)
                Center(
                  child: GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),

              // 3. TOP ACTION BAR (CLOSE BUTTON + CATEGORY BADGE)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA855F7).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isInitialized
                                ? Icons.videocam
                                : Icons.image_outlined,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.category.isNotEmpty
                                ? widget.category
                                : (_isInitialized ? 'Reel' : 'Photo'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 4. BOTTOM TITLE & CONTROLS
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.9),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title.isNotEmpty
                            ? widget.title
                            : 'Portfolio Item',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_isInitialized) ...[
                        const SizedBox(height: 8),
                        ValueListenableBuilder(
                          valueListenable: _controller!,
                          builder: (context, VideoPlayerValue value, child) {
                            final current = value.position;
                            final total = value.duration;
                            return Column(
                              children: [
                                VideoProgressIndicator(
                                  _controller!,
                                  allowScrubbing: true,
                                  colors: const VideoProgressColors(
                                    playedColor: Color(0xFFA855F7),
                                    bufferedColor: Colors.white24,
                                    backgroundColor: Colors.white10,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${_formatDuration(current)} / ${_formatDuration(total)}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        value.isPlaying
                                            ? Icons.pause_circle_filled
                                            : Icons.play_circle_filled,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      onPressed: _togglePlayPause,
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageViewFallback() {
    final targetUrl = _resolvedUrl;
    if (targetUrl.isEmpty) {
      return const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white54,
          size: 48,
        ),
      );
    }

    final localFile = File(targetUrl);
    if (localFile.existsSync()) {
      return InteractiveViewer(
        child: Center(
          child: Image.file(
            localFile,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      );
    }

    return InteractiveViewer(
      child: Center(
        child: Image.network(
          targetUrl,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFA855F7)),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_outlined, size: 48, color: Colors.white54),
                  SizedBox(height: 8),
                  Text(
                    'Photo Preview',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
