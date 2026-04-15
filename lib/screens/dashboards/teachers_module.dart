import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/teacher_model.dart';
import '../../providers/app_providers.dart';

class TeachersModule extends ConsumerStatefulWidget {
  const TeachersModule({super.key});

  @override
  ConsumerState<TeachersModule> createState() => _TeachersModuleState();
}

class _TeachersModuleState extends ConsumerState<TeachersModule> {
  String _searchQuery = '';

  // ── Sort state ──────────────────────────────────────────────────────────────
  static const _sortFields = [
    ('Name', 'name'),
    ('Subject', 'subject'),
    ('Campus', 'campus'),
  ];
  String _sortBy = 'name';
  bool _sortAsc = true;

  List<TeacherModel> _sorted(List<TeacherModel> list) {
    list = List.of(list);
    int Function(TeacherModel, TeacherModel) cmp;
    switch (_sortBy) {
      case 'subject':
        cmp = (a, b) => a.subject.compareTo(b.subject);
        break;
      case 'campus':
        cmp = (a, b) => a.campus.compareTo(b.campus);
        break;
      default:
        cmp = (a, b) => a.name.compareTo(b.name);
    }
    list.sort((a, b) => _sortAsc ? cmp(a, b) : cmp(b, a));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final teacherService = ref.watch(teacherServiceProvider);

    return Column(
      children: [
        // ── Search Bar ──────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search teachers…',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (value) =>
                setState(() => _searchQuery = value.toLowerCase()),
          ),
        ),

        // ── Sort Controls ───────────────────────────────────────────────────
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ActionChip(
                  avatar: Icon(
                    _sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                  ),
                  label: Text(_sortAsc ? 'A→Z' : 'Z→A'),
                  onPressed: () => setState(() => _sortAsc = !_sortAsc),
                ),
              ),
              ..._sortFields.map((entry) {
                final (label, key) = entry;
                final selected = _sortBy == key;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _sortBy = key),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // ── Teacher List ────────────────────────────────────────────────────
        Expanded(
          child: StreamBuilder<List<TeacherModel>>(
            stream: teacherService.getTeachersStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              var teachers = snapshot.data ?? [];
              if (_searchQuery.isNotEmpty) {
                teachers = teachers
                    .where((t) =>
                        t.name.toLowerCase().contains(_searchQuery) ||
                        t.subject.toLowerCase().contains(_searchQuery) ||
                        t.campus.toLowerCase().contains(_searchQuery))
                    .toList();
              }
              teachers = _sorted(teachers);

              if (teachers.isEmpty) {
                return const Center(child: Text('No teachers found.'));
              }

              return ListView.builder(
                itemCount: teachers.length,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemBuilder: (context, index) {
                  final teacher = teachers[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            theme.colorScheme.secondaryContainer,
                        child: Text(
                            teacher.name.substring(0, 1).toUpperCase()),
                      ),
                      title: Text(teacher.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${teacher.subject} | ${teacher.campus}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              // TODO: Implement Edit Teacher
                            },
                          ),
                          IconButton(
                            icon:
                                const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _deleteTeacher(context, teacher),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _deleteTeacher(BuildContext context, TeacherModel teacher) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete Teacher'),
        content: Text('Are you sure you want to delete ${teacher.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(teacherServiceProvider).deleteTeacher(teacher.id);
      messenger.showSnackBar(const SnackBar(content: Text('Teacher deleted successfully.')));
    }
  }
}
