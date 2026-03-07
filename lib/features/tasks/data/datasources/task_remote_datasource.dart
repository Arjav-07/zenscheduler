import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/task_entity.dart';
import '../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks({
    TaskStatus? status,
    TaskPriority? priority,
    String? assigneeId,
  });
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
  Stream<List<TaskModel>> watchTasks();
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final FirebaseFirestore firestore;
  TaskRemoteDataSourceImpl({required this.firestore});

  CollectionReference<Map<String, dynamic>> get _tasksCol =>
      firestore.collection('tasks');

  @override
  Future<List<TaskModel>> getTasks({
    TaskStatus? status,
    TaskPriority? priority,
    String? assigneeId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _tasksCol;
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }
      if (priority != null) {
        query = query.where('priority', isEqualTo: priority.name);
      }
      if (assigneeId != null) {
        query = query.where('assigneeId', isEqualTo: assigneeId);
      }
      query = query.orderBy('createdAt', descending: true);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => TaskModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    try {
      await _tasksCol.doc(task.id).set(task.toJson());
      return task;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      await _tasksCol.doc(task.id).update(task.toJson());
      return task;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _tasksCol.doc(id).delete();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<List<TaskModel>> watchTasks() {
    return _tasksCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => TaskModel.fromJson(d.data())).toList());
  }
}