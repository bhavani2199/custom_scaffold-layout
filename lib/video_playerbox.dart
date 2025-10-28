import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerBox extends StatefulWidget {
  final String? url;
  final String? filePath;
  final double? width;
  final double? height;
  final bool autoPlay;
  final bool looping;
  final bool showPlayOverlay;

  const VideoPlayerBox({
    super.key,
    this.url,
    this.filePath,
    this.width,
    this.height,
    this.autoPlay = false,
    this.looping = false,
    this.showPlayOverlay = true,
  }) : assert(url != null || filePath != null, 'Provide either url or filePath');

  @override
  State<VideoPlayerBox> createState() => _VideoPlayerBoxState();
}

class _VideoPlayerBoxState extends State<VideoPlayerBox> {
  VideoPlayerController? _controller;
  Future<void>? _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _controller?.dispose();
    _controller = null;

    // Choose controller based on provided source
    if (widget.url != null) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url!));
    } else if (!kIsWeb && widget.filePath != null) {
      _controller = VideoPlayerController.file(File(widget.filePath!));
    } else {
      _initializeFuture = Future.value();
      return;
    }

    _controller!.setLooping(widget.looping);

    _initializeFuture = _controller!.initialize().then((_) {
      if (widget.autoPlay) _controller!.play();
      if (mounted) setState(() {});
    });
}

@override
void didUpdateWidget(VideoPlayerBox oldWidget) {
  super.didUpdateWidget(oldWidget);
  if (oldWidget.url != widget.url || oldWidget.filePath != widget.filePath) {
    _initController();
    setState(() {});
  } else if (oldWidget.looping != widget.looping) {
    _controller?.setLooping(widget.looping);
  }
}

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
  final c = _controller;
  if (c == null || !c.value.isInitialized) return;
  c.value.isPlaying ? c.pause() : c.play();
}


  Widget _buildInitializedPlayer() {
    final c = _controller!;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: c,
      builder: (context, value, child) {
        if (!value.isInitialized) return const SizedBox.shrink();

        final aspect = (value.aspectRatio > 0) ? value.aspectRatio : (16 / 9);
        final video = AspectRatio(aspectRatio: aspect, child: VideoPlayer(c));

        final naturalWidth =
            (value.size.width > 0) ? value.size.width : (widget.width ?? 16);
        final naturalHeight =
            (value.size.height > 0) ? value.size.height : (widget.height ?? 9);

        return Stack(
          alignment: Alignment.center,
          children: [
            FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                  width: naturalWidth, height: naturalHeight, child: video),
            ),
            if (widget.showPlayOverlay && !value.isPlaying)
      const DecoratedBox(
        decoration: BoxDecoration(color: Colors.black26),
        child: Icon(Icons.play_arrow, color: Colors.white, size: 48),
      ),
    Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: _togglePlayPause),
      ),
    ),
  ],
);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) {
      return const Center(child: Text('No video to play'));
    }

    return FutureBuilder(
      future: _initializeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildInitializedPlayer();
      },
    );
  }
}
