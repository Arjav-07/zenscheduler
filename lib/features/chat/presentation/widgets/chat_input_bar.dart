import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

class ChatInputBar extends StatefulWidget {
  final ValueChanged<String> onSend;
  const ChatInputBar({super.key, required this.onSend});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _ctl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctl.addListener(() {
      final has = _ctl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctl.text.trim();
    if (t.isEmpty) return;
    widget.onSend(t);
    _ctl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 10,
              offset: const Offset(0, -2))
        ],
      ),
      child: SafeArea(
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _ctl,
              decoration: InputDecoration(
                hintText: AppStrings.typeMessage,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24.r),
                    borderSide: BorderSide.none),
                filled: true,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w, vertical: 10.h),
              ),
              maxLines: 4,
              minLines: 1,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
            ),
          ),
          SizedBox(width: 8.w),
          CircleAvatar(
            radius: 22.r,
            backgroundColor:
                _hasText ? AppColors.primary : AppColors.divider,
            child: IconButton(
              icon: Icon(Icons.send,
                  color: _hasText
                      ? Colors.white
                      : AppColors.textSecondaryLight,
                  size: 20.sp),
              onPressed: _hasText ? _send : null,
            ),
          ),
        ]),
      ),
    );
  }
}