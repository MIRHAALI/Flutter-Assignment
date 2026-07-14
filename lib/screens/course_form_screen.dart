import 'package:flutter/material.dart';
import '../controllers/course_controller.dart';
import '../models/course_model.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';

/// Single reusable form for both Create and Update flows.
/// If [existingCourse] is null this behaves as "Add Course"; otherwise it
/// pre-fills the fields and behaves as "Edit Course".
class CourseFormScreen extends StatefulWidget {
  final CourseController courseController;
  final CourseModel? existingCourse;

  const CourseFormScreen({
    super.key,
    required this.courseController,
    this.existingCourse,
  });

  bool get isEditing => existingCourse != null;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingCourse?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.existingCourse?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    bool success;
    if (widget.isEditing) {
      final updated = widget.existingCourse!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      success = await widget.courseController.updateCourse(updated);
    } else {
      success = await widget.courseController.addCourse(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Course updated successfully.'
                : 'Course added successfully.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.courseController.errorMessage ?? 'Something went wrong.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Course' : 'Add Course'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _titleController,
                  label: 'Course Title',
                  prefixIcon: Icons.title,
                  validator: (v) => Validators.validateEmpty(v, 'Title'),
                ),
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  prefixIcon: Icons.description_outlined,
                  validator: (v) => Validators.validateEmpty(v, 'Description'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.isEditing ? 'Save Changes' : 'Add Course'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
