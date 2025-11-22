import 'package:equatable/equatable.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationInitializing extends NotificationState {}

class NotificationReady extends NotificationState {}

class NotificationReceived extends NotificationState {
  final String title;
  final String body;
  final Map<String, dynamic> data;

  const NotificationReceived({
    required this.title,
    required this.body,
    required this.data,
  });

  @override
  List<Object?> get props => [title, body, data];
}

class NotificationTokenSaved extends NotificationState {}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}
