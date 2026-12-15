import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:uniceps/core/constants/constants.dart';

class Configs extends Equatable {
  final Locale appLanguage;
  final Locale exerciseLibLanguage;
  final Locale dietLibLanguage;
  final ThemeMode mode;
  final Goal? goal;
  final ActivityLevel? activityLevel;

  final bool workoutReminderEnabled;
  final bool measurementReminderEnabled;

  const Configs({
    required this.appLanguage,
    required this.exerciseLibLanguage,
    required this.dietLibLanguage,
    required this.mode,
    required this.goal,
    required this.activityLevel,
    required this.workoutReminderEnabled,
    required this.measurementReminderEnabled,
  });

  factory Configs.initial({required String appLanguage}) => Configs(
    appLanguage: Locale(appLanguage),
    exerciseLibLanguage: Locale(appLanguage),
    dietLibLanguage: Locale(appLanguage),
    mode: .light,
    goal: null,
    activityLevel: null,
    workoutReminderEnabled: true,
    measurementReminderEnabled: true,
  );

  factory Configs.fromJson(Map<String, dynamic> json) => Configs(
    appLanguage: Locale(json['appLanguage'] ?? 'en'),
    exerciseLibLanguage: Locale(json['exerciseLibLanguage'] ?? 'en'),
    dietLibLanguage: Locale(json['dietLibLanguage'] ?? 'en'),
    mode: ThemeMode.values.firstWhere((mode) => mode.name == json['themeMode'], orElse: () => .light),
    goal: Goal.values.where((goal) => goal.name == json['goal']).firstOrNull,
    activityLevel: ActivityLevel.values.where((al) => al.name == json['activityLevel']).firstOrNull,
    workoutReminderEnabled: json['workoutReminderEnabled'] ?? true,
    measurementReminderEnabled: json['measurementReminderEnabled'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'appLanguage': appLanguage.languageCode,
    'exerciseLibLanguage': exerciseLibLanguage.languageCode,
    'dietLibLanguage': dietLibLanguage.languageCode,
    'themeMode': mode.name,
    'goal': goal?.name,
    'activityLevel': activityLevel?.name,
    'workoutReminderEnabled': workoutReminderEnabled,
    'measurementReminderEnabled': measurementReminderEnabled,
  };

  Configs copyWith({
    Locale? appLanguage,
    Locale? exerciseLibLanguage,
    Locale? dietLibLanguage,
    ThemeMode? mode,
    Goal? goal,
    ActivityLevel? activityLevel,
    bool? workoutReminderEnabled,
    bool? measurementReminderEnabled,
  }) => Configs(
    appLanguage: appLanguage ?? this.appLanguage,
    exerciseLibLanguage: exerciseLibLanguage ?? this.exerciseLibLanguage,
    dietLibLanguage: dietLibLanguage ?? this.dietLibLanguage,
    mode: mode ?? this.mode,
    goal: goal ?? this.goal,
    activityLevel: activityLevel ?? this.activityLevel,
    workoutReminderEnabled: workoutReminderEnabled ?? this.workoutReminderEnabled,
    measurementReminderEnabled: measurementReminderEnabled ?? this.measurementReminderEnabled,
  );

  @override
  List<Object?> get props => [
    appLanguage.languageCode,
    exerciseLibLanguage.languageCode,
    dietLibLanguage.languageCode,
    mode.name,
    goal?.name,
    activityLevel?.name,
    workoutReminderEnabled,
    measurementReminderEnabled,
  ];
}
