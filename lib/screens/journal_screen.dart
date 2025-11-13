import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firstproject/constants/app_colors.dart';
import 'package:firstproject/screens/journal_entry_screen.dart';
import 'package:firstproject/services/journal_service.dart';
import 'package:intl/intl.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final JournalService _journalService = JournalService();
  List<DocumentSnapshot> journalEntries = [];
  List<DocumentSnapshot> filteredEntries = [];
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _journalService.getJournalEntries().listen((snapshot) {
      setState(() {
        journalEntries = snapshot.docs;
        filterEntries();
      });
    });
    _searchController.addListener(() {
      filterEntries();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void filterEntries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredEntries = journalEntries;
      } else {
        filteredEntries = journalEntries.where((doc) {
          final title = (doc.data() as Map<String, dynamic>)['title']?.toLowerCase() ?? '';
          return title.contains(query);
        }).toList();
      }
    });
  }

  void _toggleSearch() {
    setState(() {
      isSearching = !isSearching;
      if (!isSearching) {
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search journals...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppColors.white),
                ),
                style: const TextStyle(color: AppColors.black),
              )
            : const Text('My Journal'),
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: filteredEntries.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book, size: 64, color: AppColors.mediumGray),
                  SizedBox(height: 16),
                  Text(
                    'No journal entries yet.',
                    style: TextStyle(color: AppColors.mediumGray, fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredEntries.length,
              itemBuilder: (context, index) {
                final doc = filteredEntries[index];
                final data = doc.data() as Map<String, dynamic>;
                return _buildJournalEntry(
                  context,
                  docId: doc.id,
                  title: data['title']!,
                  content: data['content']!,
                  createdAt: data['createdAt'] as Timestamp?,
                  updatedAt: data['updatedAt'] as Timestamp?,
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryPurple,
        onPressed: () => _navigateToEntryScreen(context),
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }

  Widget _buildJournalEntry(
    BuildContext context, {
    required String docId,
    required String title,
    required String content,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    final createdDate = createdAt?.toDate();
    final updatedDate = updatedAt?.toDate();
    final formattedCreationDate =
        createdDate != null ? DateFormat('MMM d, yyyy - hh:mm a').format(createdDate) : 'N/A';
    final formattedUpdateDate =
        updatedDate != null ? DateFormat('MMM d, yyyy - hh:mm a').format(updatedDate) : 'N/A';

    return GestureDetector(
      onTap: () => _navigateToEntryScreen(
        context,
        isEditing: true,
        docId: docId,
        initialTitle: title,
        initialContent: content,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.darkGray, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Text(
                'Created: $formattedCreationDate',
                style: const TextStyle(
                  color: AppColors.mediumGray,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (updatedAt != createdAt)
                Text(
                  'Edited: $formattedUpdateDate',
                  style: const TextStyle(
                    color: AppColors.mediumGray,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToEntryScreen(
    BuildContext context, {
    bool isEditing = false,
    String? docId,
    String? initialTitle,
    String? initialContent,
  }) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => JournalEntryScreen(
          isEditing: isEditing,
          initialTitle: initialTitle,
          initialContent: initialContent,
        ),
      ),
    );

    if (result != null) {
      final action = result.remove('action');
      if (action == 'delete') {
        if (docId != null) {
          await _journalService.deleteJournalEntry(docId);
        }
      } else if (isEditing) {
        if (docId != null) {
          await _journalService.updateJournalEntry(docId, result);
        }
      } else {
        await _journalService.addJournalEntry(result);
      }
    }
  }
}
