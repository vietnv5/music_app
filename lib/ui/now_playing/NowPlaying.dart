import 'dart:math';

import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/model/song.dart';
import 'audio_layer_manager.dart';

class NowPlaying extends StatelessWidget {
  const NowPlaying({super.key, required this.playingSong, required this.songs});

  final Song playingSong;
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return NowPlayingPage(playingSong: playingSong, songs: songs);
  }
}

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({
    super.key,
    required this.playingSong,
    required this.songs,
  });

  final Song playingSong;
  final List<Song> songs;

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _imageAnimationController;
  late AudioPlayManager _audioPlayManager;
  late int _seletectedItemIndex;
  late Song _song;
  double _currentAnimationPosition = 0.0;
  bool _isShuffle = false;

  @override
  void initState() {
    super.initState();
    _currentAnimationPosition = 0.0;
    _song = widget.playingSong;
    _imageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 12000),
    );
    // _imageAnimationController.repeat();
    _audioPlayManager = AudioPlayManager(songUrl: _song.source);
    _audioPlayManager.init();
    _seletectedItemIndex = widget.songs.indexOf(widget.playingSong);
  }

  @override
  Widget build(BuildContext context) {
    final screenWith = MediaQuery.of(context).size.width;
    // final screenHeight = MediaQuery.of(context).size.height;
    const delta = 64;
    final radius = (screenWith - delta) / 2;

    // return const Scaffold(body: Center(child: Text('Now Playing')));
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text("Now Playing"),
        trailing: IconButton(onPressed: () {}, icon: Icon(Icons.more_horiz)),
      ),
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_song.album, style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              Text('___'),
              const SizedBox(height: 48),
              RotationTransition(
                turns: Tween(
                  begin: 0.0,
                  end: 1.0,
                ).animate(_imageAnimationController),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: FadeInImage.assetNetwork(
                    placeholder: 'assets/itunes_256.png',
                    image: _song.image,
                    width: screenWith - delta,
                    height: screenWith - delta,
                    imageErrorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/itunes_256.png',
                        width: screenWith - delta,
                        height: screenWith - delta,
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 64, bottom: 16),
                child: SizedBox(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.share_outlined),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      Column(
                        children: [
                          Text(
                            _song.title,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _song.artist,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium!.color,
                                ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.favorite_outline),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 32,
                  left: 24,
                  right: 34,
                  bottom: 16,
                ),
                child: _progessBar(),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 0,
                  left: 24,
                  right: 34,
                  bottom: 16,
                ),
                child: _mediaButtons(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _imageAnimationController.dispose();
    _audioPlayManager.dispose();
    super.dispose();
  }

  Widget _mediaButtons() {
    return SizedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          MediaButtonControl(
            function: _setShuffle,
            icon: Icons.shuffle,
            color: _getShuffleColor(),
            size: 24,
          ),
          MediaButtonControl(
            function: _setPrevSong,
            icon: Icons.skip_previous,
            color: Colors.deepPurple,
            size: 36,
          ),
          // MediaButtonControl(
          //   function: _playerButton,
          //   icon: Icons.play_arrow_sharp,
          //   color: Colors.deepPurple,
          //   size: 36,
          // ),
          _playerButton(),
          MediaButtonControl(
            function: _setNextSong,
            icon: Icons.skip_next,
            color: Colors.deepPurple,
            size: 36,
          ),
          MediaButtonControl(
            function: null,
            icon: Icons.repeat,
            color: Colors.deepPurple,
            size: 24,
          ),
        ],
      ),
    );
  }

  StreamBuilder<DurationState> _progessBar() {
    return StreamBuilder<DurationState>(
      stream: _audioPlayManager.durationState,
      builder: (context, snapshot) {
        final durationState = snapshot.data;
        final progress = durationState?.progress ?? Duration.zero;
        final buffered = durationState?.buffered ?? Duration.zero;
        final total = durationState?.total ?? Duration.zero;
        return ProgressBar(
          progress: progress,
          total: total,
          buffered: buffered,
          onSeek: _audioPlayManager.player.seek,
          barHeight: 5.0,
          barCapShape: BarCapShape.round,
          baseBarColor: Colors.grey.withOpacity(0.24),
          progressBarColor: Colors.green,
          bufferedBarColor: Colors.grey.withOpacity(0.3),
          thumbColor: Colors.deepPurple,
          thumbGlowColor: Colors.green.withOpacity(0.3),
          thumbRadius: 10.0,
        );
      },
    );
  }

  StreamBuilder<PlayerState> _playerButton() {
    return StreamBuilder(
      stream: _audioPlayManager.player.playerStateStream,
      builder: (context, snapshot) {
        final playState = snapshot.data;
        final processingState = playState?.processingState;
        final playing = playState?.playing;

        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _pauseRotationAnimation();
          });
          return Container(
            margin: const EdgeInsets.all(8.0),
            width: 48,
            height: 48,
            child: const CircularProgressIndicator(),
          );
        } else if (playing != true) {
          return MediaButtonControl(
            function: () {
              _audioPlayManager.player.play();
              _imageAnimationController.forward(
                from: _currentAnimationPosition,
              );
              _imageAnimationController.repeat();
            },
            icon: Icons.play_arrow,
            color: null,
            size: 48,
          );
        } else if (processingState != ProcessingState.completed) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _playRotationAnimation();
          });
          return MediaButtonControl(
            function: () {
              _audioPlayManager.player.pause();
              // _imageAnimationController.stop();
              // _currentAnimationPosition = _imageAnimationController.value;
              _pauseRotationAnimation();
            },
            icon: Icons.pause,
            color: null,
            size: 48,
          );
        } else {
          if (processingState == ProcessingState.completed) {
            // _imageAnimationController.stop();
            // _currentAnimationPosition =0.0;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _stopRotationAnimation();
            });
          }
          return MediaButtonControl(
            function: () {
              // _currentAnimationPosition = 0.0;
              // _imageAnimationController.forward(from: _currentAnimationPosition);
              // _imageAnimationController.repeat();
              _resetRotationAnimation();
              _playRotationAnimation();
              _audioPlayManager.player.seek(Duration.zero);
              _audioPlayManager.player.play();
            },
            icon: Icons.replay,
            color: null,
            size: 48,
          );
        }
      },
    );
  }

  void _setShuffle() {
    setState(() {
      _isShuffle = !_isShuffle;
    });
  }

  Color? _getShuffleColor() {
    if (_isShuffle) {
      return Colors.deepPurple;
    }
    return Colors.grey;
  }

  void _setNextSong() {
    if(_isShuffle){
      var randomIndex = Random().nextInt(widget.songs.length);
      _seletectedItemIndex = randomIndex;
    }else {
      ++_seletectedItemIndex;
    }
    if (_seletectedItemIndex >= widget.songs.length) {
      _seletectedItemIndex = _seletectedItemIndex % widget.songs.length;
    }
    final nextSong = widget.songs[_seletectedItemIndex];
    _audioPlayManager.updateSongUrl(nextSong.source);
    // _currentAnimationPosition = 0.0;
    // _imageAnimationController.forward(from: _currentAnimationPosition);
    _resetRotationAnimation();
    setState(() {
      _song = nextSong;
    });
  }

  void _setPrevSong() {
    if(_isShuffle){
      var randomIndex = Random().nextInt(widget.songs.length);
      _seletectedItemIndex = randomIndex;
    }else{
    --_seletectedItemIndex;
    }
    if (_seletectedItemIndex < 0) {
      _seletectedItemIndex = -1 *_seletectedItemIndex % widget.songs.length;

    }
    final nextSong = widget.songs[_seletectedItemIndex];
    _audioPlayManager.updateSongUrl(nextSong.source);
    // _currentAnimationPosition = 0.0;
    // _imageAnimationController.forward(from: _currentAnimationPosition);
    _resetRotationAnimation();
    setState(() {
      _song = nextSong;
    });
  }

  void _playRotationAnimation() {
    _imageAnimationController.forward(from: _currentAnimationPosition);
    _imageAnimationController.repeat();
  }

  void _pauseRotationAnimation() {
    _imageAnimationController.stop();
    _currentAnimationPosition = _imageAnimationController.value;
  }

  void _stopRotationAnimation() {
    _imageAnimationController.stop();
    // _currentAnimationPosition = 0.0;
  }

  void _resetRotationAnimation() {
    _currentAnimationPosition = 0.0;
    // _imageAnimationController.value = _currentAnimationPosition;
    _imageAnimationController.forward(from: _currentAnimationPosition);
  }
}

class MediaButtonControl extends StatefulWidget {
  final void Function()? function;
  final IconData icon;
  final double? size;
  final Color? color;

  const MediaButtonControl({
    super.key,
    required this.function,
    required this.icon,
    this.size,
    this.color,
  });

  @override
  State<MediaButtonControl> createState() => _MediaButtonControlState();
}

class _MediaButtonControlState extends State<MediaButtonControl> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: widget.function,
      icon: Icon(widget.icon),
      iconSize: widget.size,
      color: widget.color ?? Theme.of(context).colorScheme.primary,
    );
  }
}
