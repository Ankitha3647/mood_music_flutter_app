import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MoodMusicApp());
}

class MoodMusicApp extends StatelessWidget {
  const MoodMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mood Muse',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1020),
      ),
      home: const MoodHomePage(),
    );
  }
}

class MoodHomePage extends StatefulWidget {
  const MoodHomePage({super.key});

  @override
  State<MoodHomePage> createState() => _MoodHomePageState();
}

class _MoodHomePageState extends State<MoodHomePage> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final TextEditingController _searchController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Random _random = Random();
  final Set<String> _favorites = <String>{};
  StreamSubscription<PlayerState>? _playerStateSubscription;


  String _currentMood = 'Happy';
  String _selectedLanguage = 'English';
  String _voiceText = 'Say something like: I feel happy, sad, energetic, calm, romantic or party.';
  String _searchQuery = '';
  int _selectedSongIndex = 0;
  bool _isListening = false;
  bool _speechReady = false;
  bool _isLocalPlaying = false;
  String? _playingSongId;

  final List<AppLanguage> _languages = const <AppLanguage>[
    AppLanguage('English', 'en_IN', 'Hello'),
    AppLanguage('Hindi', 'hi_IN', 'Namaste'),
    AppLanguage('Kannada', 'kn_IN', 'Namaskara'),
    AppLanguage('Tamil', 'ta_IN', 'Vanakkam'),
    AppLanguage('Telugu', 'te_IN', 'Namaskaram'),
  ];

  final List<MoodProfile> _moods = const <MoodProfile>[
    MoodProfile(
      name: 'Happy',
      emoji: '🌸',
      vibe: 'Fresh flower energy',
      headline: 'Bright songs for a bright mood',
      prompt: 'Smile mode is on. Pick a track and keep the good energy flowing.',
      icon: Icons.local_florist_rounded,
      start: Color(0xFFFF8AB3),
      end: Color(0xFFFFC371),
      accent: Color(0xFFFFD166),
      keywords: <String>['happy', 'joy', 'excited', 'good', 'khush', 'smile'],
      songs: <Song>[
        Song('Happy', 'Pharrell Williams', '3:53', 'English', <String>['feel-good', 'pop'], 'assets/audio/happy_demo.mp3'),
        Song('Good Life', 'OneRepublic', '4:13', 'English', <String>['sunny', 'travel'], 'assets/audio/happy_demo.mp3'),
        Song('Firework', 'Katy Perry', '3:48', 'English', <String>['confidence', 'anthem'], 'assets/audio/happy_demo.mp3'),
        Song('Dynamite', 'BTS', '3:19', 'Korean/English', <String>['dance', 'bright'], 'assets/audio/happy_demo.mp3'),
        Song('Can\'t Stop The Feeling', 'Justin Timberlake', '3:56', 'English', <String>['dance', 'fun'], 'assets/audio/happy_demo.mp3'),
        Song('On Top Of The World', 'Imagine Dragons', '3:12', 'English', <String>['uplifting', 'roadtrip'], 'assets/audio/happy_demo.mp3'),
      ],
    ),
    MoodProfile(
      name: 'Sad',
      emoji: '🌧️',
      vibe: 'Soft rain comfort',
      headline: 'Gentle songs for slow moments',
      prompt: 'It is okay to feel low. Let the music sit with you for a while.',
      icon: Icons.cloud_rounded,
      start: Color(0xFF536976),
      end: Color(0xFF292E49),
      accent: Color(0xFF90CAF9),
      keywords: <String>['sad', 'low', 'down', 'cry', 'lonely', 'upset', 'dukhi'],
      songs: <Song>[
        Song('Someone Like You', 'Adele', '4:45', 'English', <String>['piano', 'heartbreak'], 'assets/audio/sad_demo.mp3'),
        Song('Fix You', 'Coldplay', '4:55', 'English', <String>['healing', 'soft'], 'assets/audio/sad_demo.mp3'),
        Song('Let Her Go', 'Passenger', '4:14', 'English', <String>['acoustic', 'emotional'], 'assets/audio/sad_demo.mp3'),
        Song('Talking To The Moon', 'Bruno Mars', '3:37', 'English', <String>['night', 'slow'], 'assets/audio/sad_demo.mp3'),
        Song('Memories', 'Maroon 5', '3:09', 'English', <String>['nostalgic', 'soft'], 'assets/audio/sad_demo.mp3'),
        Song('Before You Go', 'Lewis Capaldi', '3:35', 'English', <String>['deep', 'vocal'], 'assets/audio/sad_demo.mp3'),
      ],
    ),
    MoodProfile(
      name: 'Energetic',
      emoji: '⚡',
      vibe: 'Lightning boost',
      headline: 'High power tracks to move',
      prompt: 'Ready to workout, code, dance or conquer the day? Start here.',
      icon: Icons.flash_on_rounded,
      start: Color(0xFFFF512F),
      end: Color(0xFFF09819),
      accent: Color(0xFFFFF176),
      keywords: <String>['energetic', 'energy', 'workout', 'power', 'strong', 'active'],
      songs: <Song>[
        Song('Believer', 'Imagine Dragons', '3:24', 'English', <String>['gym', 'power'], 'assets/audio/energetic_demo.mp3'),
        Song('Thunder', 'Imagine Dragons', '3:07', 'English', <String>['beat', 'focus'], 'assets/audio/energetic_demo.mp3'),
        Song('Titanium', 'David Guetta ft. Sia', '4:05', 'English', <String>['strong', 'edm'], 'assets/audio/energetic_demo.mp3'),
        Song('Unstoppable', 'Sia', '3:37', 'English', <String>['motivation', 'anthem'], 'assets/audio/energetic_demo.mp3'),
        Song('Remember The Name', 'Fort Minor', '3:50', 'English', <String>['hustle', 'rap'], 'assets/audio/energetic_demo.mp3'),
        Song('Hall Of Fame', 'The Script', '3:22', 'English', <String>['winner', 'motivational'], 'assets/audio/energetic_demo.mp3'),
      ],
    ),
    MoodProfile(
      name: 'Romantic',
      emoji: '❤️',
      vibe: 'Soft love glow',
      headline: 'Warm melodies for your heart',
      prompt: 'For late-night chats, memories, crush moments and soft vibes.',
      icon: Icons.favorite_rounded,
      start: Color(0xFFFF416C),
      end: Color(0xFFFF4B2B),
      accent: Color(0xFFFFCDD2),
      keywords: <String>['romantic', 'love', 'crush', 'heart', 'pyaar', 'prem'],
      songs: <Song>[
        Song('Perfect', 'Ed Sheeran', '4:23', 'English', <String>['wedding', 'soft'], 'assets/audio/romantic_demo.mp3'),
        Song('Love Story', 'Taylor Swift', '3:55', 'English', <String>['classic', 'cute'], 'assets/audio/romantic_demo.mp3'),
        Song('All Of Me', 'John Legend', '4:29', 'English', <String>['piano', 'deep'], 'assets/audio/romantic_demo.mp3'),
        Song('Until I Found You', 'Stephen Sanchez', '2:57', 'English', <String>['retro', 'sweet'], 'assets/audio/romantic_demo.mp3'),
        Song('Just The Way You Are', 'Bruno Mars', '3:40', 'English', <String>['cute', 'pop'], 'assets/audio/romantic_demo.mp3'),
        Song('Love Me Like You Do', 'Ellie Goulding', '4:12', 'English', <String>['dreamy', 'pop'], 'assets/audio/romantic_demo.mp3'),
      ],
    ),
    MoodProfile(
      name: 'Calm',
      emoji: '🌿',
      vibe: 'Nature reset',
      headline: 'Relaxing music to breathe better',
      prompt: 'Slow down, breathe in, breathe out. This is your peaceful corner.',
      icon: Icons.spa_rounded,
      start: Color(0xFF11998E),
      end: Color(0xFF38EF7D),
      accent: Color(0xFFB2FF59),
      keywords: <String>['calm', 'relax', 'peace', 'peaceful', 'chill', 'rest'],
      songs: <Song>[
        Song('Weightless', 'Marconi Union', '8:08', 'Instrumental', <String>['ambient', 'sleep'], 'assets/audio/calm_demo.mp3'),
        Song('Sunset Lover', 'Petit Biscuit', '3:58', 'Instrumental', <String>['chill', 'sunset'], 'assets/audio/calm_demo.mp3'),
        Song('River Flows In You', 'Yiruma', '3:09', 'Piano', <String>['piano', 'study'], 'assets/audio/calm_demo.mp3'),
        Song('Ocean Eyes', 'Billie Eilish', '3:20', 'English', <String>['soft', 'dreamy'], 'assets/audio/calm_demo.mp3'),
        Song('Holocene', 'Bon Iver', '5:36', 'English', <String>['indie', 'peace'], 'assets/audio/calm_demo.mp3'),
        Song('Golden Hour', 'JVKE', '3:29', 'English', <String>['warm', 'calm'], 'assets/audio/calm_demo.mp3'),
      ],
    ),
    MoodProfile(
      name: 'Party',
      emoji: '🎉',
      vibe: 'Neon dance floor',
      headline: 'Party songs for instant fun',
      prompt: 'Turn the lights up. This playlist is made for movement.',
      icon: Icons.celebration_rounded,
      start: Color(0xFF7F00FF),
      end: Color(0xFFE100FF),
      accent: Color(0xFFFF80AB),
      keywords: <String>['party', 'dance', 'club', 'celebrate', 'fun', 'dj'],
      songs: <Song>[
        Song('Uptown Funk', 'Mark Ronson ft. Bruno Mars', '4:30', 'English', <String>['funk', 'dance'], 'assets/audio/party_demo.mp3'),
        Song('Cheap Thrills', 'Sia', '3:31', 'English', <String>['dance', 'pop'], 'assets/audio/party_demo.mp3'),
        Song('Blinding Lights', 'The Weeknd', '3:20', 'English', <String>['neon', 'retro'], 'assets/audio/party_demo.mp3'),
        Song('I Gotta Feeling', 'Black Eyed Peas', '4:49', 'English', <String>['celebration', 'classic'], 'assets/audio/party_demo.mp3'),
        Song('Wake Me Up', 'Avicii', '4:09', 'English', <String>['edm', 'festival'], 'assets/audio/party_demo.mp3'),
        Song('Timber', 'Pitbull ft. Kesha', '3:24', 'English', <String>['dance', 'party'], 'assets/audio/party_demo.mp3'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((PlayerState state) {
      if (!mounted) return;
      setState(() {
        _isLocalPlaying = state.playing;
        if (state.processingState == ProcessingState.completed) {
          _isLocalPlaying = false;
          _playingSongId = null;
        }
      });
    });
  }

  MoodProfile get _selectedMood => _moods.firstWhere((MoodProfile mood) => mood.name == _currentMood);

  AppLanguage get _currentLanguage => _languages.firstWhere(
        (AppLanguage language) => language.name == _selectedLanguage,
        orElse: () => _languages.first,
      );

  int get _safeSongIndex {
    if (_selectedSongIndex < 0) return 0;
    if (_selectedSongIndex >= _selectedMood.songs.length) return _selectedMood.songs.length - 1;
    return _selectedSongIndex;
  }

  List<Song> get _filteredSongs {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _selectedMood.songs;

    return _selectedMood.songs.where((Song song) {
      final String searchable = '${song.title} ${song.artist} ${song.language} ${song.tags.join(' ')}'.toLowerCase();
      return searchable.contains(query);
    }).toList();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final bool available = await _speech.initialize(
      onStatus: (String status) {
        if (!mounted) return;
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
      onError: (dynamic error) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _voiceText = 'Mic error: ${error.errorMsg}. Please check microphone permission.';
        });
      },
    );

    if (!available) {
      setState(() {
        _speechReady = false;
        _voiceText = 'Speech recognition is not available on this device.';
      });
      return;
    }

    setState(() {
      _speechReady = true;
      _isListening = true;
      _voiceText = 'Listening in ${_currentLanguage.name}...';
    });

    await _speech.listen(
      localeId: _currentLanguage.localeId,
      partialResults: true,
      listenFor: const Duration(seconds: 20),
      pauseFor: const Duration(seconds: 4),
      onResult: (result) {
        final String words = result.recognizedWords;
        final MoodProfile? detectedMood = _detectMood(words);

        setState(() {
          _voiceText = words.isEmpty ? 'Listening...' : words;
          if (detectedMood != null && detectedMood.name != _currentMood) {
            _currentMood = detectedMood.name;
            _selectedSongIndex = 0;
            _searchQuery = '';
            _searchController.clear();
          }
        });
      },
    );
  }

  MoodProfile? _detectMood(String text) {
    final String value = text.toLowerCase();
    if (value.trim().isEmpty) return null;

    for (final MoodProfile mood in _moods) {
      if (value.contains(mood.name.toLowerCase())) return mood;
      for (final String keyword in mood.keywords) {
        if (value.contains(keyword)) return mood;
      }
    }
    return null;
  }

  void _selectMood(MoodProfile mood) {
    setState(() {
      _currentMood = mood.name;
      _selectedSongIndex = 0;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _shuffleMood() {
    final MoodProfile newMood = _moods[_random.nextInt(_moods.length)];
    _selectMood(newMood);
  }

  void _surpriseSong() {
    setState(() {
      _selectedSongIndex = _random.nextInt(_selectedMood.songs.length);
    });
  }

  void _toggleFavorite(Song song) {
    setState(() {
      if (_favorites.contains(song.id)) {
        _favorites.remove(song.id);
      } else {
        _favorites.add(song.id);
      }
    });
  }

  bool _isPlayingSong(Song song) {
    return _playingSongId == song.id && _isLocalPlaying;
  }

  Future<void> _playLocalSong(Song song) async {
    try {
      if (_playingSongId == song.id) {
        if (_audioPlayer.playing) {
          await _audioPlayer.pause();
          setState(() => _isLocalPlaying = false);
        } else {
          await _audioPlayer.play();
          setState(() => _isLocalPlaying = true);
        }
        return;
      }

      await _audioPlayer.stop();
      await _audioPlayer.setAsset(song.localAssetPath);
      setState(() {
        _playingSongId = song.id;
        _isLocalPlaying = true;
      });
      await _audioPlayer.play();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not play local file: ${song.localAssetPath}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Uri _youtubeSearchUrl(Song song) {
    return Uri.https('www.youtube.com', '/results', <String, String>{
      'search_query': '${song.title} ${song.artist}',
    });
  }

  Future<void> _openSongOnYouTube(Song song) async {
    final Uri url = _youtubeSearchUrl(song);

    final bool opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open YouTube for ${song.title}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _playerStateSubscription?.cancel();
    _audioPlayer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MoodProfile mood = _selectedMood;
    final Song currentSong = mood.songs[_safeSongIndex];
    final List<Song> visibleSongs = _filteredSongs;

    return Scaffold(
      extendBody: true,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              mood.start,
              const Color(0xFF111827),
              mood.end,
            ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            _AmbientBlob(top: -70, left: -60, size: 210, color: mood.accent),
            _AmbientBlob(bottom: 140, right: -80, size: 230, color: mood.end),
            _AmbientBlob(top: 260, right: 24, size: 90, color: Colors.white),
            SafeArea(
              child: Column(
                children: <Widget>[
                  _AppHeader(mood: mood, favoriteCount: _favorites.length),
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 120),
                      children: <Widget>[
                        _HeroMoodCard(
                          mood: mood,
                          language: _currentLanguage,
                          onShuffleMood: _shuffleMood,
                          onSurpriseSong: _surpriseSong,
                        ),
                        const SizedBox(height: 18),
                        _SectionTitle(
                          title: 'Choose your language',
                          subtitle: 'Voice detection will use this language.',
                          icon: Icons.translate_rounded,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 48,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _languages.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (BuildContext context, int index) {
                              final AppLanguage language = _languages[index];
                              return _LanguageChip(
                                language: language,
                                selected: language.name == _selectedLanguage,
                                accent: mood.accent,
                                onTap: () => setState(() => _selectedLanguage = language.name),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        _SectionTitle(
                          title: 'Mood switcher',
                          subtitle: 'Tap a mood or say it using the mic.',
                          icon: Icons.auto_awesome_rounded,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _moods.map((MoodProfile item) {
                            return _MoodPill(
                              mood: item,
                              selected: item.name == _currentMood,
                              onTap: () => _selectMood(item),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        _VoiceCard(
                          mood: mood,
                          isListening: _isListening,
                          speechReady: _speechReady,
                          text: _voiceText,
                          onTap: _toggleListening,
                        ),
                        const SizedBox(height: 20),
                        _SearchBox(
                          accent: mood.accent,
                          controller: _searchController,
                          query: _searchQuery,
                          onChanged: (String value) => setState(() => _searchQuery = value),
                          onClear: () => setState(() => _searchQuery = ''),
                        ),
                        const SizedBox(height: 16),
                        _SectionTitle(
                          title: '${mood.name} playlist',
                          subtitle: '${visibleSongs.length} songs tuned for your mood',
                          icon: Icons.queue_music_rounded,
                        ),
                        const SizedBox(height: 12),
                        if (visibleSongs.isEmpty)
                          _EmptySongsCard(accent: mood.accent)
                        else
                          ...visibleSongs.map((Song song) {
                            final int songIndex = mood.songs.indexOf(song);
                            return _SongCard(
                              song: song,
                              accent: mood.accent,
                              active: songIndex == _selectedSongIndex,
                              playing: _isPlayingSong(song),
                              favorite: _favorites.contains(song.id),
                              onTap: () {
                                setState(() => _selectedSongIndex = songIndex);
                                _playLocalSong(song);
                              },
                              onLocalPlay: () {
                                setState(() => _selectedSongIndex = songIndex);
                                _playLocalSong(song);
                              },
                              onYouTube: () {
                                setState(() => _selectedSongIndex = songIndex);
                                _openSongOnYouTube(song);
                              },
                              onFavorite: () => _toggleFavorite(song),
                            );
                          }),
                      ],
                    ),
                  ),
                  _MiniPlayer(
                    mood: mood,
                    song: currentSong,
                    playing: _isPlayingSong(currentSong),
                    favorite: _favorites.contains(currentSong.id),
                    onPrevious: () => setState(() {
                      _selectedSongIndex = (_safeSongIndex - 1 + mood.songs.length) % mood.songs.length;
                    }),
                    onNext: () => setState(() {
                      _selectedSongIndex = (_safeSongIndex + 1) % mood.songs.length;
                    }),
                    onFavorite: () => _toggleFavorite(currentSong),
                    onLocalPlay: () => _playLocalSong(currentSong),
                    onYouTube: () => _openSongOnYouTube(currentSong),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppLanguage {
  final String name;
  final String localeId;
  final String greeting;

  const AppLanguage(this.name, this.localeId, this.greeting);
}

class MoodProfile {
  final String name;
  final String emoji;
  final String vibe;
  final String headline;
  final String prompt;
  final IconData icon;
  final Color start;
  final Color end;
  final Color accent;
  final List<String> keywords;
  final List<Song> songs;

  const MoodProfile({
    required this.name,
    required this.emoji,
    required this.vibe,
    required this.headline,
    required this.prompt,
    required this.icon,
    required this.start,
    required this.end,
    required this.accent,
    required this.keywords,
    required this.songs,
  });
}

class Song {
  final String title;
  final String artist;
  final String duration;
  final String language;
  final List<String> tags;
  final String localAssetPath;

  const Song(
    this.title,
    this.artist,
    this.duration,
    this.language,
    this.tags,
    this.localAssetPath,
  );

  String get id => '$title-$artist';
}

class _AmbientBlob extends StatelessWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double size;
  final Color color;

  const _AmbientBlob({
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.22),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: color.withOpacity(0.45),
                blurRadius: 80,
                spreadRadius: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  final MoodProfile mood;
  final int favoriteCount;

  const _AppHeader({required this.mood, required this.favoriteCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
      child: Row(
        children: <Widget>[
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withOpacity(0.16),
              border: Border.all(color: Colors.white.withOpacity(0.22)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Image.asset('assets/logo/mood_muse_logo.png'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Mood Muse',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.6),
                ),
                Text(
                  'Music that matches your feelings',
                  style: TextStyle(color: Colors.white.withOpacity(0.70), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: Colors.white.withOpacity(0.20)),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.favorite_rounded, size: 18, color: Colors.white),
                const SizedBox(width: 6),
                Text('$favoriteCount', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMoodCard extends StatelessWidget {
  final MoodProfile mood;
  final AppLanguage language;
  final VoidCallback onShuffleMood;
  final VoidCallback onSurpriseSong;

  const _HeroMoodCard({
    required this.mood,
    required this.language,
    required this.onShuffleMood,
    required this.onSurpriseSong,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${language.greeting}, your mood is',
                      style: TextStyle(color: Colors.white.withOpacity(0.68), fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0, 0.20), end: Offset.zero).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '${mood.emoji} ${mood.name}',
                        key: ValueKey<String>(mood.name),
                        style: const TextStyle(fontSize: 38, height: 1.05, fontWeight: FontWeight.w900, letterSpacing: -1.2),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mood.headline,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mood.prompt,
                      style: TextStyle(height: 1.35, color: Colors.white.withOpacity(0.74)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.92, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (BuildContext context, double value, Widget? child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  height: 82,
                  width: 82,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mood.accent.withOpacity(0.28),
                    border: Border.all(color: Colors.white.withOpacity(0.24)),
                  ),
                  child: Text(mood.emoji, style: const TextStyle(fontSize: 42)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _FunButton(
                  icon: Icons.shuffle_rounded,
                  label: 'Shuffle Mood',
                  accent: mood.accent,
                  onTap: onShuffleMood,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FunButton(
                  icon: Icons.casino_rounded,
                  label: 'Surprise Me',
                  accent: mood.accent,
                  onTap: onSurpriseSong,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionTitle({required this.title, required this.subtitle, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          height: 36,
          width: 36,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: Colors.white.withOpacity(0.64))),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final AppLanguage language;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _LanguageChip({required this.language, required this.selected, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.04 : 1,
      duration: const Duration(milliseconds: 180),
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: selected ? accent.withOpacity(0.34) : Colors.white.withOpacity(0.12),
            border: Border.all(color: selected ? accent.withOpacity(0.92) : Colors.white.withOpacity(0.18)),
          ),
          child: Row(
            children: <Widget>[
              Icon(selected ? Icons.check_circle_rounded : Icons.language_rounded, size: 18),
              const SizedBox(width: 8),
              Text(language.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodPill extends StatelessWidget {
  final MoodProfile mood;
  final bool selected;
  final VoidCallback onTap;

  const _MoodPill({required this.mood, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.05 : 1,
      duration: const Duration(milliseconds: 180),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: selected
                ? LinearGradient(colors: <Color>[mood.start.withOpacity(0.92), mood.end.withOpacity(0.92)])
                : null,
            color: selected ? null : Colors.white.withOpacity(0.11),
            border: Border.all(color: selected ? Colors.white.withOpacity(0.36) : Colors.white.withOpacity(0.16)),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(color: mood.accent.withOpacity(0.26), blurRadius: 24, offset: const Offset(0, 10)),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(mood.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(mood.name, style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceCard extends StatelessWidget {
  final MoodProfile mood;
  final bool isListening;
  final bool speechReady;
  final String text;
  final VoidCallback onTap;

  const _VoiceCard({
    required this.mood,
    required this.isListening,
    required this.speechReady,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isListening ? mood.accent.withOpacity(0.50) : Colors.white.withOpacity(0.13),
                border: Border.all(color: isListening ? mood.accent : Colors.white.withOpacity(0.20), width: 1.5),
                boxShadow: isListening
                    ? <BoxShadow>[BoxShadow(color: mood.accent.withOpacity(0.45), blurRadius: 34, spreadRadius: 4)]
                    : null,
              ),
              child: Icon(isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded, size: 34, color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isListening ? 'Listening now...' : 'Voice mood detector',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  speechReady || isListening ? text : text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(height: 1.3, color: Colors.white.withOpacity(0.72)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: isListening ? 'Stop listening' : 'Start listening',
            onPressed: onTap,
            icon: Icon(isListening ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded, size: 32),
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final Color accent;
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBox({required this.accent, required this.controller, required this.query, required this.onChanged, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: 'Search song, artist, vibe...',
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.52)),
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  controller.clear();
                  onClear();
                },
              ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
      ),
    );
  }
}

class _SongCard extends StatelessWidget {
  final Song song;
  final Color accent;
  final bool active;
  final bool playing;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onLocalPlay;
  final VoidCallback onYouTube;
  final VoidCallback onFavorite;

  const _SongCard({
    required this.song,
    required this.accent,
    required this.active,
    required this.playing,
    required this.favorite,
    required this.onTap,
    required this.onLocalPlay,
    required this.onYouTube,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: active ? Colors.white.withOpacity(0.22) : Colors.white.withOpacity(0.10),
        border: Border.all(color: active ? accent.withOpacity(0.88) : Colors.white.withOpacity(0.14)),
        boxShadow: active
            ? <BoxShadow>[BoxShadow(color: accent.withOpacity(0.20), blurRadius: 24, offset: const Offset(0, 12))]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(19),
                  gradient: LinearGradient(colors: <Color>[accent.withOpacity(0.75), Colors.white.withOpacity(0.15)]),
                ),
                child: Icon(playing ? Icons.equalizer_rounded : Icons.music_note_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withOpacity(0.66), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        _MiniTag(label: song.duration),
                        _MiniTag(label: song.language),
                        ...song.tags.take(2).map((String tag) => _MiniTag(label: tag)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: <Widget>[
                  IconButton(
                    onPressed: onFavorite,
                    icon: Icon(favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: favorite ? accent : Colors.white),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        tooltip: playing ? 'Pause local song' : 'Play local song',
                        onPressed: onLocalPlay,
                        icon: Icon(playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: Colors.white),
                      ),
                      IconButton(
                        tooltip: 'Open on YouTube',
                        onPressed: onYouTube,
                        icon: const Icon(Icons.smart_display_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;

  const _MiniTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: Colors.black.withOpacity(0.18),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.78), fontWeight: FontWeight.w700)),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  final MoodProfile mood;
  final Song song;
  final bool playing;
  final bool favorite;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onFavorite;
  final VoidCallback onLocalPlay;
  final VoidCallback onYouTube;

  const _MiniPlayer({
    required this.mood,
    required this.song,
    required this.playing,
    required this.favorite,
    required this.onPrevious,
    required this.onNext,
    required this.onFavorite,
    required this.onLocalPlay,
    required this.onYouTube,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color(0xFF050816).withOpacity(0.82),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Colors.black.withOpacity(0.28), blurRadius: 34, offset: const Offset(0, 18)),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            height: 56,
            width: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: <Color>[mood.accent.withOpacity(0.72), mood.end.withOpacity(0.55)]),
            ),
            child: Text(mood.emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.graphic_eq_rounded, size: 15, color: mood.accent),
                    const SizedBox(width: 5),
                    Text(playing ? 'Playing locally now' : 'Local player + YouTube ready', style: TextStyle(fontSize: 11.5, color: Colors.white.withOpacity(0.58), fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
                Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.58))),
              ],
            ),
          ),
          IconButton(onPressed: onPrevious, icon: const Icon(Icons.skip_previous_rounded)),
          IconButton(
            tooltip: playing ? 'Pause local song' : 'Play local song',
            onPressed: onLocalPlay,
            icon: Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(shape: BoxShape.circle, color: mood.accent.withOpacity(0.34)),
              child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
            ),
          ),
          IconButton(onPressed: onNext, icon: const Icon(Icons.skip_next_rounded)),
          IconButton(
            tooltip: 'Open on YouTube',
            onPressed: onYouTube,
            icon: const Icon(Icons.smart_display_rounded),
          ),
          IconButton(
            onPressed: onFavorite,
            icon: Icon(favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: favorite ? mood.accent : Colors.white),
          ),
        ],
      ),
    );
  }
}

class _FunButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _FunButton({required this.icon, required this.label, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: accent.withOpacity(0.22),
          border: Border.all(color: accent.withOpacity(0.44)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900))),
          ],
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassPanel({required this.child, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: Colors.white.withOpacity(0.12),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Colors.black.withOpacity(0.14), blurRadius: 30, offset: const Offset(0, 18)),
        ],
      ),
      child: child,
    );
  }
}

class _EmptySongsCard extends StatelessWidget {
  final Color accent;

  const _EmptySongsCard({required this.accent});

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: <Widget>[
          Icon(Icons.search_off_rounded, size: 42, color: accent),
          const SizedBox(height: 8),
          const Text('No songs found', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 4),
          Text('Try another song name, artist or vibe.', style: TextStyle(color: Colors.white.withOpacity(0.66))),
        ],
      ),
    );
  }
}
