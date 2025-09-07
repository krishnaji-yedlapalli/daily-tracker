part of 'initialization_cubit.dart';

sealed class InitializationState {}

final class Initializing extends InitializationState {}

final class Initialized extends InitializationState {}
