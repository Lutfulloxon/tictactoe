import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/bloc/game_bloc.dart';
import 'data/repositories/game_repository_impl.dart';
import 'data/datasources/bot_ai_datasource.dart';
import 'domain/usecases/game_usecase.dart';

void main() {
  runApp(MafiaGameApp());
}

class MafiaGameApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mafia Game',
      theme: ThemeData(
        primarySwatch: Colors.red,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      home: BlocProvider(
        create: (context) => GameBloc(
          gameUsecase: GameUsecase(
            repository: GameRepositoryImpl(
              botAiDataSource: BotAiDataSource(),
            ),
          ),
        ),
        child: HomeScreen(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
