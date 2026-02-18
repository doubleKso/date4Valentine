import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/music/presentation/bloc/music_library_bloc.dart';
import 'features/music/presentation/bloc/player_bloc.dart';
import 'features/music/presentation/pages/music_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.date_4_valentine.audio',
    androidNotificationChannelName: 'JAMJAR Playback',
    androidNotificationOngoing: true,
  );
  await configureDependencies();
  runApp(const SugarBeatsApp());
}

class SugarBeatsApp extends StatelessWidget {
  const SugarBeatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<MusicLibraryBloc>()),
        BlocProvider(create: (_) => getIt<PlayerBloc>()),
      ],
      child: MaterialApp(
        title: 'JAMJAR',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const MusicHomePage(),
      ),
    );
  }
}
