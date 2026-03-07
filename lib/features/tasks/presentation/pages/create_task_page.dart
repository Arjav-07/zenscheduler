import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/task_entity.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';

class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtl = TextEditingController();
  final _descCtl = TextEditingController();
  final _tagCtl = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  final List<String> _tags = [];

  @override
  void dispose() {
    _titleCtl.dispose();
    _descCtl.dispose();
    _tagCtl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _dueDate = d);
  }

  void _addTag() {
    final t = _tagCtl.text.trim();
    if (t.isNotEmpty && !_tags.contains(t)) {
      setState(() {
        _tags.add(t);
        _tagCtl.clear();
      });
    }
  }

  void _create() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthBloc>().state;
    final uid = auth is AuthAuthenticated ? auth.user.id : 'unknown';
    final task = TaskEntity(
      id: const Uuid().v4(),
      title: _titleCtl.text.trim(),
      description: _descCtl.text.trim(),
      priority: _priority,
      status: TaskStatus.todo,
      createdBy: uid,
      createdAt: DateTime.now(),
      dueDate: _dueDate,
      tags: _tags,
    );
    context.read<TaskBloc>().add(TaskCreateRequested(task: task));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(AppStrings.createTask, style: AppTypography.heading3),
        actions: [
          TextButton(
              onPressed: _create,
              child: Text(AppStrings.save,
                  style: AppTypography.subtitle2
                      .copyWith(color: AppColors.primary))),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleCtl,
                  decoration: const InputDecoration(
                      labelText: AppStrings.taskTitle,
                      hintText: 'Enter task title...'),
                  validator: (v) =>
                      Validators.required(v, AppStrings.taskTitle),
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: _descCtl,
                  decoration: const InputDecoration(
                      labelText: AppStrings.taskDescription,
                      hintText: 'Describe the task...',
                      alignLabelWithHint: true),
                  maxLines: 4,
                ),
                SizedBox(height: 24.h),
                Text(AppStrings.priority, style: AppTypography.subtitle2),
                SizedBox(height: 8.h),
                SegmentedButton<TaskPriority>(
                  segments: TaskPriority.values
                      .map((p) => ButtonSegment(
                          value: p,
                          label: Text(p.name[0].toUpperCase() +
                              p.name.substring(1))))
                      .toList(),
                  selected: {_priority},
                  onSelectionChanged: (v) =>
                      setState(() => _priority = v.first),
                ),
                SizedBox(height: 24.h),
                Text(AppStrings.dueDate, style: AppTypography.subtitle2),
                SizedBox(height: 8.h),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_dueDate != null
                      ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                      : 'Select due date'),
                ),
                SizedBox(height: 24.h),
                Text('Tags', style: AppTypography.subtitle2),
                SizedBox(height: 8.h),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                        controller: _tagCtl,
                        decoration:
                            const InputDecoration(hintText: 'Add a tag...'),
                        onFieldSubmitted: (_) => _addTag()),
                  ),
                  SizedBox(width: 8.w),
                  IconButton(
                      icon: const Icon(Icons.add_circle,
                          color: AppColors.primary),
                      onPressed: _addTag),
                ]),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  children: _tags
                      .map((t) => Chip(
                          label: Text(t),
                          onDeleted: () =>
                              setState(() => _tags.remove(t))))
                      .toList(),
                ),
                SizedBox(height: 32.h),
                ElevatedButton(
                    onPressed: _create,
                    child: Text(AppStrings.createTask,
                        style: AppTypography.button)),
              ]),
        ),
      ),
    );
  }
}