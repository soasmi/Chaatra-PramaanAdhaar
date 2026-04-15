import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/student_model.dart';
import '../../providers/app_providers.dart';

class StudentFormScreen extends ConsumerStatefulWidget {
  final StudentModel? student;
  const StudentFormScreen({super.key, this.student});

  @override
  ConsumerState<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends ConsumerState<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // ─── Controllers ─────────────────────────────────────────────────────────
  late TextEditingController _idController;
  late TextEditingController _primaryContactController;
  late TextEditingController _secondaryContactController;
  late TextEditingController _bloodGroupController;
  late TextEditingController _emailController;

  // Hindi controllers
  late TextEditingController _nameHiController;
  late TextEditingController _dobHiController;
  late TextEditingController _classHiController;
  late TextEditingController _yearSemHiController;
  late TextEditingController _fatherNameHiController;
  late TextEditingController _motherNameHiController;
  late TextEditingController _cityHiController;
  late TextEditingController _branchHiController;
  late TextEditingController _campusNameHiController;

  // English controllers
  late TextEditingController _nameEnController;
  late TextEditingController _dobEnController;
  late TextEditingController _classEnController;
  late TextEditingController _yearSemEnController;
  late TextEditingController _fatherNameEnController;
  late TextEditingController _motherNameEnController;
  late TextEditingController _cityEnController;
  late TextEditingController _branchEnController;
  late TextEditingController _campusNameEnController;

  bool _isSaving = false;
  bool _isAlumni = false;

  @override
  void initState() {
    super.initState();
    final s = widget.student;

    _idController = TextEditingController(text: s?.admissionId ?? '');
    _primaryContactController = TextEditingController(text: s?.primaryContactNumber ?? '');
    _secondaryContactController = TextEditingController(text: s?.secondaryContactNumber ?? '');
    _bloodGroupController = TextEditingController(text: s?.bloodGroup ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');

    _nameHiController = TextEditingController(text: s?.nameHi ?? '');
    _dobHiController = TextEditingController(text: s?.dobHi ?? '');
    _classHiController = TextEditingController(text: s?.classHi ?? '');
    _yearSemHiController = TextEditingController(text: s?.yearSemHi ?? '');
    _fatherNameHiController = TextEditingController(text: s?.fatherNameHi ?? '');
    _motherNameHiController = TextEditingController(text: s?.motherNameHi ?? '');
    _cityHiController = TextEditingController(text: s?.cityHi ?? '');
    _branchHiController = TextEditingController(text: s?.branchHi ?? '');
    _campusNameHiController = TextEditingController(text: s?.campusNameHi ?? '');

    _nameEnController = TextEditingController(text: s?.nameEn ?? '');
    _dobEnController = TextEditingController(text: s?.dobEn ?? '');
    _classEnController = TextEditingController(text: s?.classEn ?? '');
    _yearSemEnController = TextEditingController(text: s?.yearSemEn ?? '');
    _fatherNameEnController = TextEditingController(text: s?.fatherNameEn ?? '');
    _motherNameEnController = TextEditingController(text: s?.motherNameEn ?? '');
    _cityEnController = TextEditingController(text: s?.cityEn ?? '');
    _branchEnController = TextEditingController(text: s?.branchEn ?? '');
    _campusNameEnController = TextEditingController(text: s?.campusNameEn ?? '');

    _isAlumni = s?.isAlumni ?? false;

    if (s == null) _autoGenerateId();
  }

  Future<void> _autoGenerateId() async {
    final newId = await ref.read(studentServiceProvider).generateNewAdmissionId();
    if (mounted) setState(() => _idController.text = newId);
  }

  @override
  void dispose() {
    for (final c in _allControllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _allControllers => [
        _idController,
        _primaryContactController,
        _secondaryContactController,
        _bloodGroupController,
        _emailController,
        _nameHiController,
        _dobHiController,
        _classHiController,
        _yearSemHiController,
        _fatherNameHiController,
        _motherNameHiController,
        _cityHiController,
        _branchHiController,
        _campusNameHiController,
        _nameEnController,
        _dobEnController,
        _classEnController,
        _yearSemEnController,
        _fatherNameEnController,
        _motherNameEnController,
        _cityEnController,
        _branchEnController,
        _campusNameEnController,
      ];

  // ─── Save ────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final docId = widget.student?.id ??
          FirebaseFirestore.instance.collection('students').doc().id;

      final student = StudentModel(
        id: docId,
        email: _emailController.text.trim(),
        admissionId: _idController.text.trim(),
        isAlumni: _isAlumni,
        primaryContactNumber: _primaryContactController.text.trim().isEmpty
            ? null
            : _primaryContactController.text.trim(),
        secondaryContactNumber: _secondaryContactController.text.trim().isEmpty
            ? null
            : _secondaryContactController.text.trim(),
        bloodGroup: _bloodGroupController.text.trim().isEmpty
            ? null
            : _bloodGroupController.text.trim(),

        // Hindi
        nameHi: _nullIfEmpty(_nameHiController.text),
        dobHi: _nullIfEmpty(_dobHiController.text),
        classHi: _nullIfEmpty(_classHiController.text),
        yearSemHi: _nullIfEmpty(_yearSemHiController.text),
        fatherNameHi: _nullIfEmpty(_fatherNameHiController.text),
        motherNameHi: _nullIfEmpty(_motherNameHiController.text),
        cityHi: _nullIfEmpty(_cityHiController.text),
        branchHi: _nullIfEmpty(_branchHiController.text),
        campusNameHi: _nullIfEmpty(_campusNameHiController.text),

        // English
        nameEn: _nullIfEmpty(_nameEnController.text),
        dobEn: _nullIfEmpty(_dobEnController.text),
        classEn: _nullIfEmpty(_classEnController.text),
        yearSemEn: _nullIfEmpty(_yearSemEnController.text),
        fatherNameEn: _nullIfEmpty(_fatherNameEnController.text),
        motherNameEn: _nullIfEmpty(_motherNameEnController.text),
        cityEn: _nullIfEmpty(_cityEnController.text),
        branchEn: _nullIfEmpty(_branchEnController.text),
        campusNameEn: _nullIfEmpty(_campusNameEnController.text),

        // Preserve original timestamps
        createdAt: widget.student?.createdAt ?? DateTime.now(),
        photoUrl: widget.student?.photoUrl,
        qrUrl: widget.student?.qrUrl,
      );

      await ref.read(studentServiceProvider).saveStudent(student);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student saved successfully.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving student: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _nullIfEmpty(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Student' : 'Add Student'),
        actions: [
          _isSaving
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : IconButton(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  tooltip: 'Save',
                ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Common Details ───────────────────────────────────────────
              _sectionTitle('Common Details'),
              _buildField(
                'Admission ID *',
                _idController,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Admission ID is required' : null,
              ),
              _buildField('Email', _emailController,
                  keyboardType: TextInputType.emailAddress),
              _buildField(
                'Primary Contact',
                _primaryContactController,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v != null && v.isNotEmpty && v.trim().length < 10) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              _buildField(
                'Secondary Contact',
                _secondaryContactController,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v != null && v.isNotEmpty && v.trim().length < 10) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              _buildField('Blood Group', _bloodGroupController,
                  hint: 'e.g. A+, O-'),

              // Alumni toggle
              _sectionTitle('Status'),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: SwitchListTile(
                  title: const Text('Mark as Alumni'),
                  subtitle: const Text('Alumni badge will appear on profile and ID card'),
                  value: _isAlumni,
                  onChanged: (val) => setState(() => _isAlumni = val),
                ),
              ),

              // ── Hindi Details ────────────────────────────────────────────
              _sectionTitle('Hindi Details (हिंदी विवरण)'),
              _buildField(
                'नाम *',
                _nameHiController,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Hindi name is required'
                    : null,
              ),
              _buildField('जन्म तिथि', _dobHiController),
              _buildField('कक्षा', _classHiController),
              _buildField('वर्ष / सेमेस्टर', _yearSemHiController),
              _buildField('पिता का नाम', _fatherNameHiController),
              _buildField('माता का नाम', _motherNameHiController),
              _buildField('शहर', _cityHiController),
              _buildField('परिसर', _branchHiController),
              _buildField('संस्था का नाम', _campusNameHiController),

              // ── English Details ──────────────────────────────────────────
              _sectionTitle('English Details'),
              _buildField(
                'Name *',
                _nameEnController,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'English name is required'
                    : null,
              ),
              _buildField('Date of Birth', _dobEnController,
                  hint: 'DD/MM/YYYY'),
              _buildField('Class', _classEnController),
              _buildField('Year / Sem', _yearSemEnController),
              _buildField("Father's Name", _fatherNameEnController),
              _buildField("Mother's Name", _motherNameEnController),
              _buildField('City', _cityEnController),
              _buildField('Branch', _branchEnController),
              _buildField('Campus Name', _campusNameEnController),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      // Persistent save button at the bottom for easy access
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: FilledButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save),
            label: Text(_isSaving ? 'Saving…' : 'Save Student'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Widget Helpers ──────────────────────────────────────────────────────

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint ?? 'Enter $label',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
        validator: validator,
      ),
    );
  }
}
