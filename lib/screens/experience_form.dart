import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  String _title = '';
  String _description = '';
  String _category = 'full-time';
  String _thumbnail = '';
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isSubmitting = false;

  final Map<String, String> _categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate({required bool isStartDate}) async {
    final selectedDate = isStartDate ? _startedAt : _endedAt;
    final fallbackDate = isStartDate
        ? DateTime.now()
        : (_startedAt ?? DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? fallbackDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (pickedDate == null || !mounted) return;

    setState(() {
      if (isStartDate) {
        _startedAt = pickedDate;
        _startDateController.text = _formatDate(pickedDate);
      } else {
        _endedAt = pickedDate;
        _endDateController.text = _formatDate(pickedDate);
      }
    });
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final authState = context.read<AuthState>();
    final apiClient = context.read<ApiClient>();
    setState(() => _isSubmitting = true);

    try {
      final authorized = await ensureLoggedIn(context);
      if (!authorized || !mounted) return;

      var token = authState.token;
      if (token == null) return;

      final experience = Experience(
        title: _title.trim(),
        description: _description.trim(),
        category: _category,
        thumbnail: _thumbnail.trim(),
        startedAt: _startedAt!,
        endedAt: _endedAt,
      );

      Experience createdExperience;
      try {
        createdExperience = await apiClient.createExperience(
          experience,
          token: token,
        );
      } on ApiException catch (error) {
        if (error.statusCode != 401) rethrow;

        try {
          await authState.logout();
        } catch (_) {
          // Clear the local session even if the server cannot revoke the token.
        }
        if (!mounted) return;

        final loggedInAgain = await ensureLoggedIn(context);
        if (!loggedInAgain || !mounted) return;

        token = authState.token;
        if (token == null) return;
        createdExperience = await apiClient.createExperience(
          experience,
          token: token,
        );
      }

      if (!mounted) return;
      await _showSuccessDialog(createdExperience);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        try {
          await authState.logout();
        } catch (_) {
          // AuthState clears the local token in its finally block.
        }
        if (!mounted) return;
        await ensureLoggedIn(context);
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not add experience (status ${error.statusCode}).',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showSuccessDialog(Experience experience) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Experience added successfully!'),
          content: Text('${experience.title} was created (201 Created).'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Stay here'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const ExperienceListScreen(),
                  ),
                );
              },
              child: const Text('View Experiences'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Experience'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                maxLength: 255,
                decoration: _decoration(
                  'Title',
                  hint: 'e.g. Teaching Assistant',
                ),
                onChanged: (value) => _title = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title cannot be empty.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                maxLines: 4,
                decoration: _decoration('Description'),
                onChanged: (value) => _description = value,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description cannot be empty.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: _decoration('Category'),
                initialValue: _category,
                items: _categories.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _startDateController,
                readOnly: true,
                onTap: () => _pickDate(isStartDate: true),
                decoration: _decoration('Start date')
                    .copyWith(suffixIcon: const Icon(Icons.calendar_today)),
                validator: (_) =>
                    _startedAt == null ? 'Choose a start date.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _endDateController,
                readOnly: true,
                onTap: () => _pickDate(isStartDate: false),
                decoration: _decoration('End date (optional)')
                    .copyWith(suffixIcon: const Icon(Icons.calendar_today)),
                validator: (_) {
                  if (_endedAt != null &&
                      _startedAt != null &&
                      _endedAt!.isBefore(_startedAt!)) {
                    return 'End date must be on or after the start date.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                keyboardType: TextInputType.url,
                decoration: _decoration(
                  'Thumbnail URL (optional)',
                  hint: 'https://example.com/image.jpg',
                ),
                onChanged: (value) => _thumbnail = value.trim(),
                validator: (value) {
                  final url = value?.trim() ?? '';
                  if (url.isEmpty) return null;

                  final uri = Uri.tryParse(url);
                  if (uri == null ||
                      !{'http', 'https'}.contains(uri.scheme) ||
                      uri.host.isEmpty) {
                    return 'Enter a valid http or https URL.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
