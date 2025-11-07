import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';

class AddReminderScreen extends StatefulWidget {
  final String? reminderId;

  const AddReminderScreen({super.key, this.reminderId});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isEditMode = false;
  Reminder? _existingReminder;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.reminderId != null;

    if (_isEditMode) {
      // Load existing reminder data
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final provider = context.read<ReminderProvider>();
        _existingReminder = provider.getReminderById(widget.reminderId!);

        if (_existingReminder != null) {
          setState(() {
            _titleController.text = _existingReminder!.title;
            _descriptionController.text = _existingReminder!.description;
            _selectedDate = _existingReminder!.dateTime;
            _selectedTime = TimeOfDay.fromDateTime(_existingReminder!.dateTime);
          });
        }
      });
    } else {
      // Set default time to 1 hour from now for new reminders
      final now = DateTime.now();
      _selectedDate = now.add(const Duration(hours: 1));
      _selectedTime = TimeOfDay.fromDateTime(_selectedDate);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Pengingat' : 'Tambah Pengingat'),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  hintText: 'Contoh: Rapat Tim',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),

              // Description Field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  hintText: 'Tambahkan detail pengingat',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),

              // Date Picker
              Card(
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Tanggal'),
                  subtitle: Text(DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(height: 12),

              // Time Picker
              Card(
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Waktu'),
                  subtitle: Text(_selectedTime.format(context)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _pickTime,
                ),
              ),
              const SizedBox(height: 24),

              // Combined DateTime Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.notifications_active,
                      color: Colors.blue, size: 32),
                    const SizedBox(height: 8),
                    const Text(
                      'Pengingat akan muncul pada:',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getFullDateTime(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _saveReminder,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isEditMode ? 'Simpan Perubahan' : 'Buat Pengingat',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getFullDateTime() {
    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    return DateFormat('EEEE, dd MMMM yyyy\nHH:mm WIB').format(dateTime);
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Combine date and time
    final reminderDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    // Check if the time is in the past
    if (reminderDateTime.isBefore(DateTime.now())) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Waktu pengingat tidak boleh di masa lalu'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final provider = context.read<ReminderProvider>();

    try {
      if (_isEditMode && _existingReminder != null) {
        // Update existing reminder
        final updatedReminder = _existingReminder!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          dateTime: reminderDateTime,
        );
        await provider.updateReminder(_existingReminder!.id, updatedReminder);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pengingat berhasil diperbarui')),
          );
          Navigator.pop(context);
        }
      } else {
        // Create new reminder
        final newReminder = Reminder(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          dateTime: reminderDateTime,
        );
        await provider.addReminder(newReminder);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pengingat berhasil dibuat')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pengingat: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
