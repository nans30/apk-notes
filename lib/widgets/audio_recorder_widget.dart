
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';

class AudioRecorderWidget extends StatefulWidget {
  final RecorderController recorderController;
  final String? audioPath;
  final bool isRecording;

  const AudioRecorderWidget({
    super.key,
    required this.recorderController,
    this.audioPath,
    required this.isRecording,
  });

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  late final PlayerController _playerController;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _playerController = PlayerController();
    if (widget.audioPath != null) {
      _preparePlayer();
    }
    _playerController.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  Future<void> _preparePlayer() async {
    await _playerController.preparePlayer(
      path: widget.audioPath!,
      shouldExtractWaveform: true,
      noOfSamples: 100,
      volume: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant AudioRecorderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.audioPath != oldWidget.audioPath && widget.audioPath != null) {
      _preparePlayer();
    }
  }

  @override
  void dispose() {
    _playerController.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _playerController.pausePlayer();
    } else {
      await _playerController.startPlayer(finishMode: FinishMode.pause);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (!widget.isRecording)
            IconButton(
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white),
              onPressed: _togglePlay,
            ),
          Expanded(
            child: widget.isRecording
                ? AudioWaveforms(
                    size: const Size(double.infinity, 50.0),
                    recorderController: widget.recorderController,
                    waveStyle: const WaveStyle(
                      waveColor: Colors.white,
                      extendWaveform: true,
                      showMiddleLine: false,
                    ),
                  )
                : AudioFileWaveforms(
                    size: const Size(double.infinity, 50.0),
                    playerController: _playerController,
                    enableSeekGesture: true,
                    waveformType: WaveformType.long,
                    playerWaveStyle: const PlayerWaveStyle(
                      fixedWaveColor: Colors.white54,
                      liveWaveColor: Colors.white,
                      spacing: 6,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
