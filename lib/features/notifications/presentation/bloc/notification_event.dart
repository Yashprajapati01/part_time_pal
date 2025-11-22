import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class InitializeFcmEvent extends NotificationEvent {}

class SaveFcmTokenEvent extends NotificationEvent {
  final String userId;

  const SaveFcmTokenEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class NotificationReceivedEvent extends NotificationEvent {
  final RemoteMessage message;

  const NotificationReceivedEvent(this.message);

  @override
  List<Object?> get props => [message];
}

class NotificationClickedEvent extends NotificationEvent {
  final Map<String, dynamic> data;

  const NotificationClickedEvent(this.data);

  @override
  List<Object?> get props => [data];
}
