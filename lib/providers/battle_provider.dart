import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/player.dart';
import '../models/question.dart';
import '../repositories/trivia_repository.dart';
import 'player_provider.dart';

class BattleState {
  final List<Question> questions;
  final int currentQuestionIndex;
  final int monsterHp;
  final int maxMonsterHp;
  final bool isGameOver;
  final bool isVictory;
  final bool hasLevelledUp;
  final String? feedback;

  BattleState({
    required this.questions,
    this.currentQuestionIndex = 0,
    this.monsterHp = 100,
    this.maxMonsterHp = 100,
    this.isGameOver = false,
    this.isVictory = false,
    this.hasLevelledUp = false,
    this.feedback,
  });

  Question get currentQuestion => questions[currentQuestionIndex];

  BattleState copyWith({
    List<Question>? questions,
    int? currentQuestionIndex,
    int? monsterHp,
    int? maxMonsterHp,
    bool? isGameOver,
    bool? isVictory,
    bool? hasLevelledUp,
    String? feedback,
  }) {
    return BattleState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      monsterHp: monsterHp ?? this.monsterHp,
      maxMonsterHp: maxMonsterHp ?? this.maxMonsterHp,
      isGameOver: isGameOver ?? this.isGameOver,
      isVictory: isVictory ?? this.isVictory,
      hasLevelledUp: hasLevelledUp ?? this.hasLevelledUp,
      feedback: feedback,
    );
  }
}

class BattleParams {
  final int? category;
  final String? difficulty;

  BattleParams({this.category, this.difficulty});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BattleParams && runtimeType == other.runtimeType && category == other.category && difficulty == other.difficulty;

  @override
  int get hashCode => category.hashCode ^ difficulty.hashCode;
}

final triviaRepositoryProvider = Provider((ref) => TriviaRepository());

final battleProvider = StateNotifierProvider.family<BattleNotifier, AsyncValue<BattleState>, BattleParams>((ref, params) {
  final repo = ref.watch(triviaRepositoryProvider);
  return BattleNotifier(repo, ref, params.category, params.difficulty);
});

class BattleNotifier extends StateNotifier<AsyncValue<BattleState>> {
  final TriviaRepository _repo;
  final Ref _ref;
  final int? category;
  final String? difficulty;

  BattleNotifier(this._repo, this._ref, this.category, this.difficulty) : super(const AsyncValue.loading()) {
    startBattle();
  }

  Future<void> startBattle() async {
    try {
      final questions = await _repo.fetchQuestions(category: category, difficulty: difficulty);
      state = AsyncValue.data(BattleState(
        questions: questions,
        monsterHp: 100,
        maxMonsterHp: 100,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void answerQuestion(String answer) {
    final currentState = state.value;
    if (currentState == null || currentState.isGameOver) return;

    final isCorrect = answer == currentState.currentQuestion.correctAnswer;
    
    if (isCorrect) {
      final damage = _ref.read(playerProvider).value?.attack ?? 10;
      final newMonsterHp = currentState.monsterHp - damage;
      
      if (newMonsterHp <= 0) {
        // Victory!
        _ref.read(playerProvider.notifier).addGold(50);
        _ref.read(playerProvider.notifier).addXp(100).then((levelledUp) {
          state = AsyncValue.data(currentState.copyWith(
            monsterHp: 0,
            isGameOver: true,
            isVictory: true,
            hasLevelledUp: levelledUp,
            feedback: 'VICTORY! You defeated the monster!',
          ));
        });
      } else {
        // Next Question
        if (currentState.currentQuestionIndex < currentState.questions.length - 1) {
          state = AsyncValue.data(currentState.copyWith(
            monsterHp: newMonsterHp,
            currentQuestionIndex: currentState.currentQuestionIndex + 1,
            feedback: 'CORRECT! You dealt $damage damage.',
          ));
        } else {
          // No more questions but monster alive? (Shouldn't happen with enough questions)
          state = AsyncValue.data(currentState.copyWith(
            monsterHp: newMonsterHp,
            isGameOver: true,
            isVictory: false,
            feedback: 'BATTLE ENDS: Monster still stands...',
          ));
        }
      }
    } else {
      // Wrong Answer - Player takes damage
      final player = _ref.read(playerProvider).value;
      if (player != null) {
        final newHp = player.currentHp - 20;
        _ref.read(playerProvider.notifier).updatePlayer(player.copyWith(currentHp: newHp));
        
        if (newHp <= 0) {
          state = AsyncValue.data(currentState.copyWith(
            isGameOver: true,
            isVictory: false,
            feedback: 'DEFEAT... You have fallen in battle.',
          ));
        } else {
          // Next Question
          if (currentState.currentQuestionIndex < currentState.questions.length - 1) {
            state = AsyncValue.data(currentState.copyWith(
              currentQuestionIndex: currentState.currentQuestionIndex + 1,
              feedback: 'WRONG! You took 20 damage.',
            ));
          } else {
            state = AsyncValue.data(currentState.copyWith(
              isGameOver: true,
              isVictory: false,
              feedback: 'BATTLE ENDS: You retreated.',
            ));
          }
        }
      }
    }
  }
}
