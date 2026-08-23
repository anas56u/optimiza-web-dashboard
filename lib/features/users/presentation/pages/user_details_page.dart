import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/user_entity.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/domain/entities/task_entity.dart';
import '../../../training_plans/presentation/providers/training_plan_provider.dart';
import '../../../training_plans/domain/entities/training_plan_entity.dart';

class UserDetailsPage extends StatefulWidget {
  final UserEntity user;

  const UserDetailsPage({super.key, required this.user});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks(userId: widget.user.id);
      context.read<TrainingPlanProvider>().fetchPlans();
    });
  }

  void _showCreateTaskDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CreateTaskDialog(traineeId: widget.user.id),
    );
    if (mounted) {
      context.read<TaskProvider>().fetchTasks(userId: widget.user.id);
    }
  }

  void _showCreatePlanDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CreatePlanDialog(traineeId: widget.user.id),
    );
    if (mounted) {
      context.read<TrainingPlanProvider>().fetchPlans();
    }
  }

  Color _getRoleColor(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN': return AppTheme.primaryRed;
      case 'SUPERVISOR': return AppTheme.info;
      case 'TRAINEE': return AppTheme.success;
      default: return AppTheme.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(widget.user.role);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: Text('User Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          backgroundColor: AppTheme.surface,
          elevation: 0,
          scrolledUnderElevation: 1,
          iconTheme: const IconThemeData(color: AppTheme.textPrimary),
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ═══ Left: Profile Card ═══
            SingleChildScrollView(
              child: Container(
                width: 340,
                margin: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  boxShadow: AppTheme.shadowMd,
                ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Gradient header
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [roleColor, roleColor.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusXl),
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Decorative circles
                        Positioned(
                          top: -20, right: -20,
                          child: Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -10, left: 20,
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Avatar overlapping header
                  Transform.translate(
                    offset: const Offset(0, -45),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            shape: BoxShape.circle,
                            boxShadow: AppTheme.shadowMd,
                          ),
                          child: CircleAvatar(
                            radius: 52,
                            backgroundColor: AppTheme.surfaceDim,
                            backgroundImage: widget.user.profileImageUrl != null
                                ? NetworkImage(widget.user.profileImageUrl!)
                                : null,
                            child: widget.user.profileImageUrl == null
                                ? Text(
                                    widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
                                    style: GoogleFonts.poppins(fontSize: 36, color: roleColor, fontWeight: FontWeight.w700),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.user.name,
                          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.user.jobTitle ?? 'Employee',
                          style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: roleColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            widget.user.role,
                            style: GoogleFonts.poppins(color: roleColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Info section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Transform.translate(
                      offset: const Offset(0, -20),
                      child: Column(
                        children: [
                          const Divider(color: AppTheme.borderLight),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceDim,
                                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                ),
                                child: const Icon(Icons.email_outlined, color: AppTheme.textTertiary, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(widget.user.email,
                                  style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textSecondary)),
                              ),
                            ],
                          ),
                          if (widget.user.supervisors.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Divider(color: AppTheme.borderLight),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Supervisors',
                                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8, runSpacing: 8,
                                children: widget.user.supervisors.map((sup) {
                                  return Chip(
                                    label: Text(sup.name, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
                                    backgroundColor: AppTheme.surfaceDim,
                                    side: BorderSide(color: AppTheme.borderLight),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                          if (widget.user.trainees.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Divider(color: AppTheme.borderLight),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Trainees',
                                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8, runSpacing: 8,
                                children: widget.user.trainees.map((trainee) {
                                  return Chip(
                                    label: Text(trainee.name, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
                                    backgroundColor: AppTheme.surfaceDim,
                                    side: BorderSide(color: AppTheme.borderLight),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),

            // ═══ Right: Tabs (Tasks & Plans) ═══
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 24, bottom: 24, right: 24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  boxShadow: AppTheme.shadowMd,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceDim,
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        ),
                        child: TabBar(
                          indicator: BoxDecoration(
                            color: AppTheme.primaryRed,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: AppTheme.textSecondary,
                          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          tabs: const [
                            Tab(text: 'Assigned Tasks'),
                            Tab(text: 'Training Plans'),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppTheme.borderLight),
                    Expanded(
                      child: TabBarView(
                        children: [_buildTasksTab(), _buildTrainingPlansTab()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksTab() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tasks Overview',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ElevatedButton.icon(
                onPressed: _showCreateTaskDialog,
                icon: const Icon(Icons.add, size: 18),
                label: Text('Assign Task', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.tasks.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed));
                }
                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(provider.errorMessage!, style: GoogleFonts.poppins(color: AppTheme.error)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context.read<TaskProvider>().fetchTasks(userId: widget.user.id),
                          child: Text('إعادة المحاولة', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ));
                }
                if (provider.tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(color: AppTheme.surfaceDim, shape: BoxShape.circle),
                          child: Icon(Icons.assignment_turned_in_outlined, size: 40, color: AppTheme.textTertiary),
                        ),
                        const SizedBox(height: 16),
                        Text('No tasks assigned yet',
                          style: GoogleFonts.poppins(fontSize: 15, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: provider.tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _buildTaskCard(provider.tasks[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrainingPlansTab() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Training Plans Overview',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ElevatedButton.icon(
                onPressed: _showCreatePlanDialog,
                icon: const Icon(Icons.add, size: 18),
                label: Text('Create Plan', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Consumer<TrainingPlanProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.plans.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed));
                }
                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(provider.errorMessage!, style: GoogleFonts.poppins(color: AppTheme.error)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context.read<TrainingPlanProvider>().fetchPlans(),
                          child: Text('إعادة المحاولة', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ));
                }
                final userPlans = provider.plans.where((p) => p.traineeId == widget.user.id).toList();
                if (userPlans.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(color: AppTheme.surfaceDim, shape: BoxShape.circle),
                          child: Icon(Icons.fitness_center_outlined, size: 40, color: AppTheme.textTertiary),
                        ),
                        const SizedBox(height: 16),
                        Text('No training plans yet',
                          style: GoogleFonts.poppins(fontSize: 15, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: userPlans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _buildPlanCard(userPlans[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

 Widget _buildTaskCard(TaskEntity task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm, // استخدام الظلال لإعطاء عمق
        border: Border.all(color: AppTheme.borderLight), // حد خفيف وناعم
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.info.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.assignment_outlined, color: AppTheme.info),
        ),
        title: Text(
          task.title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 14, color: AppTheme.textTertiary),
              const SizedBox(width: 4),
              Text(
                'Supervisor: ${task.supervisor.name}',
                style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: task.status == 'COMPLETED' 
                ? AppTheme.success.withOpacity(0.1) 
                : AppTheme.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          ),
          child: Text(
            task.status,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: task.status == 'COMPLETED' ? AppTheme.success : AppTheme.warning,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(TrainingPlanEntity plan) {
    // تنسيق التاريخ ليكون مقروءاً
    final startDateStr = "${plan.startDate.year}-${plan.startDate.month.toString().padLeft(2, '0')}-${plan.startDate.day.toString().padLeft(2, '0')}";
    final endDateStr = "${plan.endDate.year}-${plan.endDate.month.toString().padLeft(2, '0')}-${plan.endDate.day.toString().padLeft(2, '0')}";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: const Icon(Icons.book, color: AppTheme.success, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Training Plan',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.description,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: AppTheme.borderLight, height: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: AppTheme.textTertiary),
                    const SizedBox(width: 6),
                    Text(
                      'Start: $startDateStr',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.event_available, size: 14, color: AppTheme.textTertiary),
                    const SizedBox(width: 6),
                    Text(
                      'End: $endDateStr',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// CREATE TASK DIALOG
// ═══════════════════════════════════════════════════════════

class _CreateTaskDialog extends StatefulWidget {
  final int traineeId;
  const _CreateTaskDialog({Key? key, required this.traineeId}) : super(key: key);

  @override
  State<_CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<_CreateTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isSubmitting = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final provider = context.read<TaskProvider>();
    final success = await provider.createTask(_titleCtrl.text.trim(), _descCtrl.text.trim(), 1, widget.traineeId);
    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Task assigned successfully!', style: GoogleFonts.poppins()), backgroundColor: AppTheme.success));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Error', style: GoogleFonts.poppins()), backgroundColor: AppTheme.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Assign New Task', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titleCtrl,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: const InputDecoration(labelText: 'Task Title'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('Assign Task', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// CREATE PLAN DIALOG
// ═══════════════════════════════════════════════════════════

class _CreatePlanDialog extends StatefulWidget {
  final int traineeId;
  const _CreatePlanDialog({Key? key, required this.traineeId}) : super(key: key);

  @override
  State<_CreatePlanDialog> createState() => _CreatePlanDialogState();
}

class _CreatePlanDialogState extends State<_CreatePlanDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();
  bool _isSubmitting = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final provider = context.read<TrainingPlanProvider>();
    final success = await provider.createPlan(
      description: _descCtrl.text.trim(),
      startDate: _startCtrl.text.trim(),
      endDate: _endCtrl.text.trim(),
      traineeId: widget.traineeId,
    );
    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Plan created successfully!', style: GoogleFonts.poppins()), backgroundColor: AppTheme.success));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Error', style: GoogleFonts.poppins()), backgroundColor: AppTheme.error));
      }
    }
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryRed,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create Training Plan', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _descCtrl,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startCtrl,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        suffixIcon: Icon(Icons.calendar_today, size: 18, color: AppTheme.textTertiary),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(context, _startCtrl),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextFormField(
                      controller: _endCtrl,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        suffixIcon: Icon(Icons.calendar_today, size: 18, color: AppTheme.textTertiary),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(context, _endCtrl),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('Create Plan', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
