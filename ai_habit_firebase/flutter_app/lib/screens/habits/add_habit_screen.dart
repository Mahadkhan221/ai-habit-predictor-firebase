import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/habits_provider.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/error_snack.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int _targetDays = 7;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      await ref.read(habitsActionProvider.notifier).addHabit(
            name: _nameCtrl.text,
            description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
            targetDays: _targetDays,
          );
      if (mounted) {
        showSuccessSnack(context, 'Habit added!');
        context.pop();
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Habit')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Habit Name *',
                  hintText: 'e.g. Morning Run',
                  prefixIcon: Icon(Icons.edit_outlined,
                      color: Colors.white38, size: 20),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  prefixIcon: Icon(Icons.notes_outlined,
                      color: Colors.white38, size: 20),
                ),
              ),
              const SizedBox(height: 20),
              // Target days selector
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Target: $_targetDays day(s) per week',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500)),
                    Slider(
                      value: _targetDays.toDouble(),
                      min: 1,
                      max: 7,
                      divisions: 6,
                      activeColor: const Color(0xFF7C4DFF),
                      label: '$_targetDays',
                      onChanged: (v) =>
                          setState(() => _targetDays = v.round()),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('1',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 12)),
                        Text('7',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 12)),
                      ],
                    )
                  ],
                ),
              ),
              const Spacer(),
              LoadingButton(
                  label: 'Save Habit',
                  loading: _loading,
                  onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
