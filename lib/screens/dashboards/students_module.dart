import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/student_model.dart';
import '../../providers/app_providers.dart';
import '../../services/import_service.dart';
import '../forms/student_form_screen.dart';

class StudentsModule extends ConsumerStatefulWidget {
  const StudentsModule({super.key});

  @override
  ConsumerState<StudentsModule> createState() => _StudentsModuleState();
}

class _StudentsModuleState extends ConsumerState<StudentsModule> {
  String _searchQuery = '';
  bool _isImporting = false;

  // ── Sort state ──────────────────────────────────────────────────────────────
  static const _sortFields = [
    ('Name', 'name'),
    ('Class', 'class'),
    ('Semester', 'sem'),
    ('Branch', 'branch'),
    ('Campus', 'campus'),
    ('Admission ID', 'admId'),
  ];
  String _sortBy = 'name';
  bool _sortAsc = true;

  List<StudentModel> _sorted(List<StudentModel> list) {
    list = List.of(list);
    int Function(StudentModel, StudentModel) cmp;
    switch (_sortBy) {
      case 'class':
        cmp = (a, b) => (a.classEn ?? a.classHi ?? '').compareTo(b.classEn ?? b.classHi ?? '');
        break;
      case 'sem':
        cmp = (a, b) => (a.yearSemEn ?? a.yearSemHi ?? '').compareTo(b.yearSemEn ?? b.yearSemHi ?? '');
        break;
      case 'branch':
        cmp = (a, b) => (a.branchEn ?? a.branchHi ?? '').compareTo(b.branchEn ?? b.branchHi ?? '');
        break;
      case 'campus':
        cmp = (a, b) => (a.campusNameEn ?? a.campusNameHi ?? '').compareTo(b.campusNameEn ?? b.campusNameHi ?? '');
        break;
      case 'admId':
        cmp = (a, b) => a.admissionId.compareTo(b.admissionId);
        break;
      default:
        cmp = (a, b) => (a.nameEn ?? a.nameHi ?? '').compareTo(b.nameEn ?? b.nameHi ?? '');
    }
    list.sort((a, b) => _sortAsc ? cmp(a, b) : cmp(b, a));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final studentService = ref.watch(studentServiceProvider);

    return Column(
      children: [
        // ── Search + Import Bar ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search students…',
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
              const SizedBox(width: 12),
              _isImporting
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : ElevatedButton.icon(
                      onPressed: _importCsv,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('CSV'),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
            ],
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

        // ── Student List ────────────────────────────────────────────────────
        Expanded(
          child: StreamBuilder<List<StudentModel>>(
            stream: studentService.getStudentsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              var students = snapshot.data ?? [];
              if (_searchQuery.isNotEmpty) {
                students = students
                    .where((s) =>
                        (s.nameEn?.toLowerCase().contains(_searchQuery) ??
                            false) ||
                        (s.nameHi?.contains(_searchQuery) ?? false) ||
                        (s.classEn?.toLowerCase().contains(_searchQuery) ?? false) ||
                        (s.branchEn?.toLowerCase().contains(_searchQuery) ?? false) ||
                        (s.branchHi?.contains(_searchQuery) ?? false) ||
                        (s.campusNameEn?.toLowerCase().contains(_searchQuery) ?? false) ||
                        (s.yearSemEn?.toLowerCase().contains(_searchQuery) ?? false) ||
                        (s.admissionId
                                .toLowerCase()
                                .contains(_searchQuery)))
                    .toList();
              }
              students = _sorted(students);

              if (students.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No students found.',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: students.length,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemBuilder: (context, index) {
                  final student = students[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            theme.colorScheme.primaryContainer,
                        backgroundImage: student.photoUrl != null &&
                                student.photoUrl!.isNotEmpty
                            ? NetworkImage(student.photoUrl!)
                            : null,
                        child: student.photoUrl == null ||
                                student.photoUrl!.isEmpty
                            ? Text(
                                (student.nameEn?.isNotEmpty == true)
                                    ? student.nameEn!
                                        .substring(0, 1)
                                        .toUpperCase()
                                    : '?',
                              )
                            : null,
                      ),
                      title: Text(
                        student.nameEn ?? student.nameHi ?? 'Unknown',
                        style:
                            const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${student.admissionId.isEmpty ? 'No ID' : student.admissionId}'
                        ' | ${student.campusNameEn ?? student.campusNameHi ?? 'No Campus'}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ── Edit button ─────────────────────────────────
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                color: Colors.blue),
                            tooltip: 'Edit student',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      StudentFormScreen(student: student),
                                ),
                              );
                            },
                          ),
                          // ── Delete button ───────────────────────────────
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            tooltip: 'Delete student',
                            onPressed: () =>
                                _deleteStudent(context, student),
                          ),
                        ],
                      ),
                      onTap: () => context.push('/student/${student.id}'),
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

  // ─── CSV Import ────────────────────────────────────────────────────────────

  Future<void> _importCsv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (result == null) return; // User cancelled

    final fileBytes = result.files.first.bytes;
    if (fileBytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read file bytes.')),
        );
      }
      return;
    }

    setState(() => _isImporting = true);

    try {
      // Try UTF-8 first; fall back to Latin-1 for Windows Excel exports
      String csvString;
      try {
        csvString = utf8.decode(fileBytes);
      } on FormatException {
        csvString = latin1.decode(fileBytes);
      }

      final importResult =
          await ref.read(importServiceProvider).importFromCsv(csvString);

      if (mounted) {
        _showImportResultDialog(importResult);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  void _showImportResultDialog(ImportResult result) {
    final allSuccess = result.failureCount == 0;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              allSuccess ? Icons.check_circle : Icons.warning_amber_rounded,
              color: allSuccess ? Colors.green : Colors.orange,
            ),
            const SizedBox(width: 8),
            const Text('Import Results'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary chips
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.check, size: 16,
                        color: Colors.white),
                    label: Text('${result.successCount} imported'),
                    backgroundColor: Colors.green,
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                  if (result.failureCount > 0)
                    Chip(
                      avatar: const Icon(Icons.close, size: 16,
                          color: Colors.white),
                      label: Text('${result.failureCount} failed'),
                      backgroundColor: Colors.red,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                ],
              ),

              // Error listing
              if (result.errors.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Details:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: result.errors.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ',
                              style: TextStyle(color: Colors.red)),
                          Expanded(
                            child: Text(
                              result.errors[i],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ─── Delete Student ────────────────────────────────────────────────────────

  Future<void> _deleteStudent(BuildContext context, StudentModel student) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text(
            'Delete ${student.nameEn ?? student.nameHi ?? 'this student'}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(studentServiceProvider).deleteStudent(student.id);
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Student deleted.'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    }
  }
}
