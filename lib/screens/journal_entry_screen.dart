import 'package:flutter/material.dart';
import 'package:firstproject/constants/app_colors.dart';
import 'package:intl/intl.dart';

class JournalEntryScreen extends StatefulWidget {
  final bool isEditing;
  final String? initialTitle;
  final String? initialContent;
  final String? initialDate;

  const JournalEntryScreen({
    super.key,
    this.isEditing = false,
    this.initialTitle,
    this.initialContent,
    this.initialDate,
  });

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  late String _currentDate;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _titleController.text = widget.initialTitle ?? '';
      _contentController.text = widget.initialContent ?? '';
      _currentDate = widget.initialDate ?? _getFormattedDate();
    } else {
      _currentDate = _getFormattedDate();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  String _getFormattedDate() {
    return DateFormat('MMM d, yyyy').format(DateTime.now());
  }

  void _saveEntry() {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and content cannot be empty.')),
      );
      return;
    }

    final result = {
      'action': 'save',
      'date': _currentDate,
      'title': _titleController.text,
      'content': _contentController.text,
    };
    Navigator.pop(context, result);
  }

  void _deleteEntry() {
    Navigator.pop(context, {'action': 'delete'});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Journal' : 'New Journal'),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.white),
              onPressed: _deleteEntry,
              tooltip: 'Delete',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _currentDate,
              style: const TextStyle(
                color: AppColors.mediumGray,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.black, fontSize: 24, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: 'Title',
                labelStyle: TextStyle(color: AppColors.primaryPurple, fontSize: 18),
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primaryPurple, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(color: AppColors.darkGray, fontSize: 18),
              decoration: const InputDecoration(
                labelText: 'Content',
                alignLabelWithHint: true,
                labelStyle: TextStyle(color: AppColors.primaryPurple, fontSize: 18),
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primaryPurple, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryPurple,
        onPressed: _saveEntry,
        child: const Icon(Icons.save, color: AppColors.white),
      ),
    );
  }
}
