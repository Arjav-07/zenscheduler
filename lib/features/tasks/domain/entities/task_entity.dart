import 'package:equatable/equatable.dart';

enum TaskPriority { low, medium, high, critical }

enum TaskStatus { todo, inProgress, review, done }

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final String createdBy;
  final String? assigneeId;
  final String? assigneeName;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final List<String> tags;
  final String? chatRoomId;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdBy,
    this.assigneeId,
    this.assigneeName,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.tags = const [],
    this.chatRoomId,
  });

  bool get isOverdue =>
      dueDate != null &&
      dueDate!.isBefore(DateTime.now()) &&
      status != TaskStatus.done;

  @override
  List<Object?> get props => [id, title, status, priority, createdAt];
}