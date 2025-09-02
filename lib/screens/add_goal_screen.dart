import 'package:flutter/material.dart';

import '../models/goal.dart';
import '../services/goal_service.dart';

class AddGoalScreen extends StatefulWidget {
  final String? goalId; // For editing existing goals

  const AddGoalScreen({super.key, this.goalId});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final GoalService _goalService = GoalService.instance;

  GoalCategory _selectedCategory = GoalCategory.career;
  Priority _selectedPriority = Priority.medium;
  EnergyLevel _selectedEnergyLevel = EnergyLevel.medium;
  TimeEstimate _selectedTimeEstimate = TimeEstimate.medium;
  GoalStatus _selectedStatus = GoalStatus.notStarted;
  DateTime? _selectedDeadline;
  bool _isRecurring = false;
  int? _recurringDays;

  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.goalId != null;
    if (_isEditing) {
      _loadGoalForEditing();
    }
  }

  Future<void> _loadGoalForEditing() async {
    setState(() => _isLoading = true);
    final goal = await _goalService.getGoalById(widget.goalId!);
    if (goal != null) {
      setState(() {
        _titleController.text = goal.title;
        _descriptionController.text = goal.description;
        _selectedCategory = goal.category;
        _selectedPriority = goal.priority;
        _selectedEnergyLevel = goal.energyRequirement;
        _selectedTimeEstimate = goal.timeEstimate;
        _selectedStatus = goal.status;
        _selectedDeadline = goal.deadline;
        _isRecurring = goal.isRecurring;
        _recurringDays = goal.recurringDays;
      });
    }
    setState(() => _isLoading = false);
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
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: _buildAppBar(),
      body: _isLoading ? _buildLoadingState() : _buildForm(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Image.asset(
          'assets/icons/arrow_back_icon.png',
          width: 20,
          height: 20,
        ),
      ),
      title: Text(
        _isEditing ? 'Edit Goal' : 'New Goal',
        style: const TextStyle(
          fontFamily: 'SF Pro Display',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1F2937),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saveGoal,
          child: Text(
            _isEditing ? 'Update' : 'Save',
            style: const TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4F46E5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: 'Basic Information',
              child: Column(
                children: [
                  _buildTextField(
                    controller: _titleController,
                    label: 'Goal Title',
                    hint: 'Enter your goal title',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Goal title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Describe your goal (optional)',
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Category & Priority',
              child: Column(
                children: [
                  _buildCategorySelector(),
                  const SizedBox(height: 16),
                  _buildPrioritySelector(),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Requirements',
              child: Column(
                children: [
                  _buildEnergyLevelSelector(),
                  const SizedBox(height: 16),
                  _buildTimeEstimateSelector(),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Timeline',
              child: Column(
                children: [
                  _buildDeadlineSelector(),
                  const SizedBox(height: 16),
                  _buildRecurringToggle(),
                ],
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 24),
              _buildSection(
                title: 'Status',
                child: _buildStatusSelector(),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'SF Pro Display',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'SF Pro Text',
              color: Color(0xFF9CA3AF),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          style: const TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: GoalCategory.values.map((category) {
            final isSelected = _selectedCategory == category;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedCategory = category),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? category.color.withOpacity(0.1)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          isSelected ? category.color : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        category.iconPath,
                        width: 24,
                        height: 24,
                        color: isSelected
                            ? category.color
                            : const Color(0xFF6B7280),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        category.displayName,
                        style: TextStyle(
                          fontFamily: 'SF Pro Text',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? category.color
                              : const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Priority',
          style: TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: Priority.values.map((priority) {
            final isSelected = _selectedPriority == priority;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedPriority = priority),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? priority.color.withOpacity(0.1)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          isSelected ? priority.color : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Text(
                    priority.displayName,
                    style: TextStyle(
                      fontFamily: 'SF Pro Text',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color:
                          isSelected ? priority.color : const Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEnergyLevelSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Energy Level Required',
          style: TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: EnergyLevel.values.map((energy) {
            final isSelected = _selectedEnergyLevel == energy;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedEnergyLevel = energy),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF4F46E5).withOpacity(0.1)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF4F46E5)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        energy.iconPath,
                        width: 20,
                        height: 20,
                        color: isSelected
                            ? const Color(0xFF4F46E5)
                            : const Color(0xFF6B7280),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        energy.displayName
                            .split(' ')[0], // Just "High", "Medium", "Low"
                        style: TextStyle(
                          fontFamily: 'SF Pro Text',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF4F46E5)
                              : const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimeEstimateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Time Estimate',
          style: TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: TimeEstimate.values.map((time) {
            final isSelected = _selectedTimeEstimate == time;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedTimeEstimate = time),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF4F46E5).withOpacity(0.1)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF4F46E5)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Text(
                    time.displayName,
                    style: TextStyle(
                      fontFamily: 'SF Pro Text',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF4F46E5)
                          : const Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDeadlineSelector() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Deadline (Optional)',
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectDeadline,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/icons/calendar_icon.png',
                        width: 16,
                        height: 16,
                        color: const Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedDeadline != null
                            ? '${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}'
                            : 'Select deadline',
                        style: TextStyle(
                          fontFamily: 'SF Pro Text',
                          fontSize: 14,
                          color: _selectedDeadline != null
                              ? const Color(0xFF374151)
                              : const Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_selectedDeadline != null) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => setState(() => _selectedDeadline = null),
            icon: Image.asset(
              'assets/icons/close_icon.png',
              width: 16,
              height: 16,
              color: const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRecurringToggle() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Switch(
                value: _isRecurring,
                onChanged: (value) => setState(() {
                  _isRecurring = value;
                  if (!value) _recurringDays = null;
                }),
                activeColor: const Color(0xFF4F46E5),
              ),
              const SizedBox(width: 8),
              const Text(
                'Recurring Goal',
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
        if (_isRecurring) ...[
          const SizedBox(width: 16),
          Container(
            width: 80,
            child: TextFormField(
              initialValue: _recurringDays?.toString() ?? '',
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final days = int.tryParse(value);
                setState(() => _recurringDays = days);
              },
              decoration: InputDecoration(
                hintText: 'Days',
                hintStyle: const TextStyle(
                  fontFamily: 'SF Pro Text',
                  color: Color(0xFF9CA3AF),
                  fontSize: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide:
                      const BorderSide(color: Color(0xFF4F46E5), width: 2),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              style: const TextStyle(
                fontFamily: 'SF Pro Text',
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status',
          style: TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: GoalStatus.values.map((status) {
            final isSelected = _selectedStatus == status;
            return GestureDetector(
              onTap: () => setState(() => _selectedStatus = status),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? status.color.withOpacity(0.1)
                      : const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? status.color : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Text(
                  status.displayName,
                  style: TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? status.color : const Color(0xFF6B7280),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _selectDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDeadline ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: const Color(0xFF4F46E5),
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final goal = Goal(
      id: widget.goalId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      priority: _selectedPriority,
      energyRequirement: _selectedEnergyLevel,
      timeEstimate: _selectedTimeEstimate,
      deadline: _selectedDeadline,
      status: _selectedStatus,
      createdAt: _isEditing
          ? DateTime.now()
          : DateTime
              .now(), // This would need to be loaded from existing goal in real editing
      updatedAt: DateTime.now(),
      isRecurring: _isRecurring,
      recurringDays: _recurringDays,
    );

    final success = await _goalService.saveGoal(goal);

    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save goal. Please try again.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }
  }
}

