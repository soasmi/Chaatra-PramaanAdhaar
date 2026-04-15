import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/student_model.dart';
import '../providers/app_providers.dart';
import '../utils/app_constants.dart';
import 'forms/student_form_screen.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  final String studentId;

  const StudentProfileScreen({
    super.key,
    required this.studentId,
  });

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  bool _isGeneratingPdf = false;

  // ─── QR / PDF Download ─────────────────────────────────────────────────────

  void _showQrSheet(BuildContext context, StudentModel student) {
    final url = AppConstants.studentProfileUrl(student.id);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              student.nameEn ?? student.nameHi ?? 'Student QR Code',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              student.admissionId,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: QrImageView(
                data: url,
                version: QrVersions.auto,
                size: 220,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Colors.black,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadIdCard(StudentModel student) async {
    if (_isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    try {
      await ref.read(pdfServiceProvider).generateIdCard(student);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final studentService = ref.watch(studentServiceProvider);

    // True when no admin is logged in → public / scanner view
    final isPublicView = ref.watch(authStateProvider).value == null;

    return Scaffold(
      body: StreamBuilder<StudentModel?>(
        stream: studentService.studentStream(widget.studentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Error loading profile: ${snapshot.error}'));
          }

          final student = snapshot.data;
          if (student == null) {
            return _buildNotFound(context);
          }

          return CustomScrollView(
            slivers: [
              // ── Collapsing App Bar ──────────────────────────────────────
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: theme.colorScheme.primary,
                // ── AppBar Actions ──────────────────────────────────────
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.qr_code_2,
                      color: Colors.white,
                      size: 28,
                    ),
                    tooltip: 'Show QR Code',
                    onPressed: () => _showQrSheet(context, student),
                  ),
                  if (!isPublicView)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.white, size: 24),
                      tooltip: 'Edit Student',
                      onPressed: () => _openEditForm(student),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    student.nameEn ?? student.nameHi ?? 'Profile',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 6)
                      ],
                    ),
                  ),
                  background: Hero(
                    tag: 'profile_pic_${student.id}',
                    child: _buildProfileBackground(student, theme),
                  ),
                ),
              ),

              // ── Profile Content ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Alumni badge
                      if (student.isAlumni) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.amber.shade300, width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.workspace_premium,
                                  color: Colors.amber),
                              SizedBox(width: 8),
                              Text('Alumni',
                                  style: TextStyle(
                                      color: Colors.amber,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Info rows
                      _infoRow(context, Icons.badge_outlined,
                          'Admission ID', student.admissionId),
                      _infoRow(context, Icons.translate,
                          'Name (Hindi)', student.nameHi),
                      _infoRow(context, Icons.cake_outlined,
                          'Date of Birth', student.dobEn ?? student.dobHi),
                      _infoRow(context, Icons.bloodtype_outlined,
                          'Blood Group', student.bloodGroup),
                      _infoRow(context, Icons.school_outlined,
                          'Campus',
                          student.campusNameEn ?? student.campusNameHi),
                      _infoRow(context, Icons.category_outlined,
                          'Class / Branch',
                          _join([
                            student.classEn ?? student.classHi,
                            student.branchEn ?? student.branchHi
                          ])),
                      _infoRow(context, Icons.phone_outlined,
                          'Contact', student.primaryContactNumber),
                      _infoRow(context, Icons.emergency_outlined,
                          'Emergency', student.secondaryContactNumber),
                      _infoRow(context, Icons.person_outline,
                          "Father's Name",
                          student.fatherNameEn ?? student.fatherNameHi),
                      _infoRow(context, Icons.person_outline,
                          "Mother's Name",
                          student.motherNameEn ?? student.motherNameHi),

                      const SizedBox(height: 16),

                      // ── Prominent Download Button ──────────────────────
                      OutlinedButton.icon(
                        onPressed: _isGeneratingPdf
                            ? null
                            : () => _downloadIdCard(student),
                        icon: _isGeneratingPdf
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2))
                            : const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('Download ID Card (PDF)'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),

      // Edit FAB (admin only)
      floatingActionButton: isPublicView
          ? null
          : StreamBuilder<StudentModel?>(
              stream: studentService.studentStream(widget.studentId),
              builder: (context, snapshot) {
                final student = snapshot.data;
                if (student == null) return const SizedBox.shrink();
                return FloatingActionButton.extended(
                  onPressed: () => _openEditForm(student),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                );
              },
            ),
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  void _openEditForm(StudentModel student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentFormScreen(student: student),
      ),
    );
  }

  Widget _buildProfileBackground(StudentModel student, ThemeData theme) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (student.photoUrl != null && student.photoUrl!.isNotEmpty)
          Image.network(
            student.photoUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _photoPlaceholder(theme),
          )
        else
          _photoPlaceholder(theme),
        // Gradient overlay for readability of AppBar title
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black54],
              stops: [0.5, 1.0],
            ),
          ),
        ),
      ],
    );
  }

  Widget _photoPlaceholder(ThemeData theme) {
    return Container(
      color: theme.colorScheme.primaryContainer,
      child: const Icon(Icons.person, size: 100, color: Colors.white54),
    );
  }

  Widget _buildNotFound(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Student not found.',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
      BuildContext context, IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey,
                          letterSpacing: 0.5,
                        )),
                const SizedBox(height: 2),
                Text(value, style: Theme.of(context).textTheme.bodyLarge),
                const Divider(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _join(List<String?> parts) {
    final result =
        parts.where((p) => p != null && p.isNotEmpty).join(' · ');
    return result.isEmpty ? null : result;
  }
}
