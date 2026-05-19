
import 'song_model.dart';

Map<String, List<Song>> moodSongs = {
  'Happy': [
    Song(
      title: 'Happy',
      artist: 'Pharrell Williams',
      url: 'https://www.youtube.com/watch?v=ZbZSe6N_BXs',
    ),
    Song(
      title: 'Can’t Stop the Feeling',
      artist: 'Justin Timberlake',
      url: 'https://www.youtube.com/watch?v=ru0K8uYEZWw',
    ),
  ],

  'Sad': [
    Song(
      title: 'Someone Like You',
      artist: 'Adele',
      url: 'https://www.youtube.com/watch?v=hLQl3WQQoQ0',
    ),
    Song(
      title: 'Let Her Go',
      artist: 'Passenger',
      url: 'https://www.youtube.com/watch?v=RBumgq5yVrA',
    ),
  ],

  'Relaxed': [
    Song(
      title: 'Weightless',
      artist: 'Marconi Union',
      url: 'https://www.youtube.com/',
    ),
    Song(
      title: 'Sunset Lover',
      artist: 'Petit Biscuit',
      url: 'https://www.youtube.com/watch?v=4fQeaM62mOY',
    ),
  ],

  'Angry': [
    Song(
      title: 'Stronger',
      artist: 'Kanye West',
      url: 'https://www.youtube.com/watch?v=PsO6ZnUZI0g',
    ),
    Song(
      title: 'Numb',
      artist: 'Linkin Park',
      url: 'https://www.youtube.com/watch?v=kXYiU_JCYtU',
    ),
  ],

  'Energetic': [
    Song(
      title: 'Believer',
      artist: 'Imagine Dragons',
      url: 'https://www.youtube.com/watch?v=7wtfhZwyrcc',
    ),
    Song(
      title: 'Eye of the Tiger',
      artist: 'Survivor',
      url: 'https://www.youtube.com/watch?v=btPJPFnesV4',
    ),
  ],
};
