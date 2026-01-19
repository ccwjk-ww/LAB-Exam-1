import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/subject_provider.dart';
import '../models/homework.dart';

class HomeworkListScreen extends StatefulWidget {
  const HomeworkListScreen({Key? key}) : super(key: key);

  @override
  State<HomeworkListScreen> createState() => _HomeworkListScreenState();
}

class _HomeworkListScreenState extends State<HomeworkListScreen> {
  String? _subjectId;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_subjectId == null) {
      _subjectId = ModalRoute.of(context)?.settings.arguments as String?;
    }

    if (_subjectId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('ไม่พบรายวิชา')),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Consumer<SubjectProvider>(
          builder: (context, provider, child) {
            final subject = provider.getSubjectById(_subjectId!);
            return Text(subject?.name ?? 'การบ้าน');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: HomeworkSearchDelegate(_subjectId!),
              );
            },
          ),
        ],
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, provider, child) {
          final subject = provider.getSubjectById(_subjectId!);

          if (subject == null) {
            return const Center(child: Text('ไม่พบรายวิชา'));
          }

          final homeworks = subject.homeworks.where((homework) {
            return homework.title
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
                homework.description
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase());
          }).toList();

          if (homeworks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon(
                  //   Icons.assignment,
                  //   size: 80,
                  //   color: Colors.grey[400],
                  // ),
                  const SizedBox(height: 16),
                  Text(
                    'ยังไม่มีการบ้าน',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'กดปุ่ม + เพื่อเพิ่มการบ้านใหม่',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: homeworks.length,
            onReorder: (oldIndex, newIndex) {
              // Find actual indices in the original list
              final actualOldIndex = subject.homeworks.indexOf(homeworks[oldIndex]);
              final actualNewIndex = subject.homeworks.indexOf(homeworks[newIndex > oldIndex ? newIndex - 1 : newIndex]);
              provider.reorderHomeworks(_subjectId!, actualOldIndex, actualNewIndex);
            },
            itemBuilder: (context, index) {
              final homework = homeworks[index];
              return _buildHomeworkCard(
                context,
                homework,
                isDark,
                provider,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed(
            '/add-homework',
            arguments: _subjectId,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHomeworkCard(
      BuildContext context,
      Homework homework,
      bool isDark,
      SubjectProvider provider,
      ) {
    final dueDate = _parseDueDate(homework.dueDate);
    final isOverdue = dueDate != null && dueDate.isBefore(DateTime.now());
    final daysUntilDue = dueDate?.difference(DateTime.now()).inDays;

    return Dismissible(
      key: Key(homework.id),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('ยืนยันการลบ'),
              content: Text('ต้องการลบการบ้าน "${homework.title}" หรือไม่?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('ยกเลิก'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('ลบ'),
                ),
              ],
            ),
          );
        } else {
          Navigator.of(context).pushNamed(
            '/add-homework',
            arguments: {'subjectId': _subjectId, 'homework': homework},
          );
          return false;
        }
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          provider.deleteHomework(_subjectId!, homework.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('ลบ "${homework.title}" แล้ว')),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: isDark ? 4 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      homework.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? Colors.red.withOpacity(0.2)
                          : (daysUntilDue != null && daysUntilDue <= 3
                          ? Colors.orange.withOpacity(0.2)
                          : Colors.green.withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isOverdue
                          ? 'เลยกำหนด'
                          : (daysUntilDue != null && daysUntilDue <= 3
                          ? 'ใกล้กำหนด'
                          : 'ปกติ'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isOverdue
                            ? Colors.red
                            : (daysUntilDue != null && daysUntilDue <= 3
                            ? Colors.orange
                            : Colors.green),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                homework.description,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: isOverdue ? Colors.red : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'วันที่ส่ง: ${homework.dueDate}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isOverdue ? Colors.red : Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime? _parseDueDate(String dateStr) {
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      return null;
    }
  }
}

class HomeworkSearchDelegate extends SearchDelegate<String> {
  final String subjectId;

  HomeworkSearchDelegate(this.subjectId);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final provider = Provider.of<SubjectProvider>(context);
    final subject = provider.getSubjectById(subjectId);

    if (subject == null) {
      return const Center(child: Text('ไม่พบรายวิชา'));
    }

    final results = subject.homeworks
        .where((homework) =>
    homework.title.toLowerCase().contains(query.toLowerCase()) ||
        homework.description.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (results.isEmpty) {
      return const Center(child: Text('ไม่พบการบ้าน'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final homework = results[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(homework.title),
            subtitle: Text(homework.description),
            trailing: Text(homework.dueDate),
            onTap: () {
              Navigator.of(context).pushNamed(
                '/add-homework',
                arguments: {'subjectId': subjectId, 'homework': homework},
              );
            },
          ),
        );
      },
    );
  }
}