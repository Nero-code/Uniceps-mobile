import 'package:dartz/dartz.dart';
import 'package:uniceps/app/data/models/practice_models/extensions.dart';
import 'package:uniceps/app/data/models/practice_models/t_session_model.dart';
import 'package:uniceps/app/data/sources/local/dal_practice/t_session_local_source.dart';
import 'package:uniceps/app/domain/classes/practice_entities/t_log.dart';
import 'package:uniceps/app/domain/classes/practice_entities/t_session.dart';
import 'package:uniceps/app/domain/classes/routine_classes/routine.dart';
import 'package:uniceps/app/domain/classes/routine_classes/routine_day.dart';
import 'package:uniceps/app/domain/classes/routine_classes/routine_heat.dart';
import 'package:uniceps/app/domain/contracts/practice/i_practice_contract.dart';
import 'package:uniceps/core/errors/failure.dart';

class PracticeRepo implements IPracticeContract {
  PracticeRepo({required ITSessionLocalSourceContract localSource}) : _localSource = localSource;
  final ITSessionLocalSourceContract _localSource;

  TSessionModel? _session;

  @override
  Future<Either<Failure, Tuple2<Routine, int?>>> getCurrentRoutine() async {
    try {
      final res = await _localSource.getCurrentRoutine();
      if (res.head != null) {
        return Right(Tuple2(res.head!.toEntity(), res.tail));
      } else {
        return const Left(EmptyCacheFailure(errorMessage: ""));
      }
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RoutineDay>> getPracticeDay(int dayId) async {
    try {
      final res = await _localSource.getPracticeDay(dayId);
      return Right(res.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TSession>> getPreviousSession() async {
    try {
      _session = await _localSource.getPreviousSession();

      if (_session != null) return Right(_session!.toEntity());
      return const Left(EmptyCacheFailure(errorMessage: ""));
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TSession>> startTrainingSession(int dayId, String dayName) async {
    try {
      _session = await _localSource.startTrainingSession(dayId, dayName);

      return Right(_session!.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TSession>> logSetComplete(TLog log, double progress) async {
    if (_session == null) {
      return const Left(EmptyCacheFailure(errorMessage: "Null TSession!!!"));
    }

    try {
      final totalProgress = _session!.progress + progress;
      final res = await _localSource.logSet(log.toDto(), totalProgress);

      final oldLogIndex = _session!.logs.indexWhere((e) => e.id! == res.id!);
      if (oldLogIndex == -1) {
        // if logs doesn't contain log, Then add it.
        _session!.logs.add(res);
        _session = _session!.copyWith(progress: totalProgress);
      } else {
        // else update it.
        _session!.logs[oldLogIndex] = res;
      }

      return Right(_session!.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> finishTrainingSession(TSession session, bool full) async {
    try {
      await _localSource.finishTrainingSession(session.toDto(), full);
      _session = null;
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Tuple2<Routine, RoutineHeat?>>> getCurrentRoutineWithHeat() async {
    try {
      final res = await _localSource.getCurrentRoutineWithHeat();
      if (res.head != null) {
        res.head!.daysDto.sort((a, b) => a.index.compareTo(b.index));
        return Right(Tuple2(res.head!.toEntity(), res.tail));
      }
      return const Left(EmptyCacheFailure(errorMessage: ""));
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: ""));
    }
  }

  @override
  Future<Either<Failure, Unit>> cancelSession(TSession session) async {
    try {
      await _localSource.deleteSession(session.id!);
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(errorMsg: ''));
    }
  }
}
