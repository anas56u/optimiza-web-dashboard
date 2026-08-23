import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/user_provider.dart';
import 'user_details_page.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  String _searchQuery = '';
  String _selectedRole = 'All';
  final List<String> _roleFilters = ['All', 'ADMIN', 'SUPERVISOR', 'TRAINEE', 'EMPLOYEE'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  void _showUserFormDialog([UserEntity? user]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _UserFormDialog(userToEdit: user),
    );
  }

  List<UserEntity> _filterUsers(List<UserEntity> users) {
    return users.where((user) {
      final matchesSearch = user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesRole = _selectedRole == 'All' || user.role == _selectedRole;
      return matchesSearch && matchesRole;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.users.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryRed),
            );
          }

          if (provider.errorMessage != null && provider.users.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.error_outline, color: AppTheme.error, size: 40),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    provider.errorMessage!,
                    style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => provider.fetchUsers(),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text('Retry', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          }

          final filteredUsers = _filterUsers(provider.users);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 700;
              final pagePadding = isNarrow ? 16.0 : 28.0;
              final gridSpacing = isNarrow ? 12.0 : 20.0;

              return Padding(
                padding: EdgeInsets.all(pagePadding),
                child: Column(
                  children: [
                    // ═══ Header: Search + Filters ═══
                    Container(
                      padding: EdgeInsets.all(isNarrow ? 14 : 20),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        boxShadow: AppTheme.shadowSm,
                      ),
                      child: isNarrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Search
                                TextField(
                                  onChanged: (v) => setState(() => _searchQuery = v),
                                  style: GoogleFonts.poppins(fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: 'Search users...',
                                    prefixIcon: Icon(Icons.search, color: AppTheme.textTertiary, size: 20),
                                    filled: true,
                                    fillColor: AppTheme.surfaceDim,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Role Filter Chips
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: _roleFilters.map((role) {
                                      final isActive = _selectedRole == role;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: FilterChip(
                                          label: Text(
                                            role,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                                              color: isActive ? Colors.white : AppTheme.textSecondary,
                                            ),
                                          ),
                                          selected: isActive,
                                          selectedColor: AppTheme.primaryRed,
                                          backgroundColor: AppTheme.surfaceDim,
                                          checkmarkColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                            side: BorderSide(
                                              color: isActive ? AppTheme.primaryRed : AppTheme.borderLight,
                                            ),
                                          ),
                                          onSelected: (_) => setState(() => _selectedRole = role),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Count + Create button row
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceDim,
                                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                      ),
                                      child: Text(
                                        '${filteredUsers.length} users',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    ElevatedButton.icon(
                                      onPressed: () => _showUserFormDialog(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryRed,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                        ),
                                        elevation: 0,
                                      ),
                                      icon: const Icon(Icons.add, size: 18),
                                      label: Text(
                                        'Create User',
                                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                // Search
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    onChanged: (v) => setState(() => _searchQuery = v),
                                    style: GoogleFonts.poppins(fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'Search users by name or email...',
                                      prefixIcon: Icon(Icons.search, color: AppTheme.textTertiary, size: 20),
                                      filled: true,
                                      fillColor: AppTheme.surfaceDim,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Role Filter Chips
                                Expanded(
                                  flex: 4,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: _roleFilters.map((role) {
                                        final isActive = _selectedRole == role;
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 8),
                                          child: FilterChip(
                                            label: Text(
                                              role,
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                                                color: isActive ? Colors.white : AppTheme.textSecondary,
                                              ),
                                            ),
                                            selected: isActive,
                                            selectedColor: AppTheme.primaryRed,
                                            backgroundColor: AppTheme.surfaceDim,
                                            checkmarkColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                              side: BorderSide(
                                                color: isActive ? AppTheme.primaryRed : AppTheme.borderLight,
                                              ),
                                            ),
                                            onSelected: (_) => setState(() => _selectedRole = role),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // User count badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceDim,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                  ),
                                  child: Text(
                                    '${filteredUsers.length} users',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Create User Button
                                ElevatedButton.icon(
                                  onPressed: () => _showUserFormDialog(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                    ),
                                    elevation: 0,
                                  ),
                                  icon: const Icon(Icons.add, size: 20),
                                  label: Text(
                                    'Create User',
                                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 24),

                    // ═══ User Grid ═══
                    Expanded(
                      child: filteredUsers.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color: AppTheme.surfaceDim,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.people_outline,
                                      size: 48,
                                      color: AppTheme.textTertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'No users found',
                                    style: GoogleFonts.poppins(
                                      color: AppTheme.textSecondary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Try adjusting your search or filter.',
                                    style: GoogleFonts.poppins(
                                      color: AppTheme.textTertiary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () => provider.fetchUsers(),
                              color: AppTheme.primaryRed,
                              child: GridView.builder(
                                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 340,
                                  childAspectRatio: 0.88,
                                  crossAxisSpacing: gridSpacing,
                                  mainAxisSpacing: gridSpacing,
                                ),
                                itemCount: filteredUsers.length,
                                itemBuilder: (context, index) {
                                  final user = filteredUsers[index];
                                  return _UserCard(
                                    user: user,
                                    onEdit: () => _showUserFormDialog(user),
                                    onDelete: () => _confirmDelete(user, provider),
                                    onView: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => UserDetailsPage(user: user),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(UserEntity user, UserProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 24),
            ),
            const SizedBox(width: 16),
            Text('Delete User', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${user.name}? This action cannot be undone.',
          style: GoogleFonts.poppins(color: AppTheme.textSecondary, height: 1.5),
        ),
        actionsPadding: const EdgeInsets.all(20),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              elevation: 0,
            ),
            child: Text('Delete', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await provider.deleteUser(user.id);
      if (!success && provider.errorMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage!, style: GoogleFonts.poppins()),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════
// USER CARD WIDGET
// ═══════════════════════════════════════════════════════════

class _UserCard extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onView;

  const _UserCard({
    required this.user,
    required this.onEdit,
    required this.onDelete,
    required this.onView,
  });

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  bool _isHovered = false;

  Color _getRoleColor(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return AppTheme.primaryRed;
      case 'SUPERVISOR':
        return AppTheme.info;
      case 'TRAINEE':
        return AppTheme.success;
      default:
        return AppTheme.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(widget.user.role);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: _isHovered ? roleColor.withOpacity(0.3) : AppTheme.borderLight,
          ),
          boxShadow: _isHovered ? AppTheme.shadowMd : AppTheme.shadowSm,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top accent line
            Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [roleColor, roleColor.withOpacity(0.5)],
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLg)),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Column(
                  children: [
                    // Role badge
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: roleColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: Text(
                          widget.user.role,
                          style: GoogleFonts.poppins(
                            color: roleColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Avatar
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.surfaceDim,
                      backgroundImage: widget.user.profileImageUrl != null
                          ? NetworkImage(widget.user.profileImageUrl!)
                          : null,
                      child: widget.user.profileImageUrl == null
                          ? Text(
                              widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                color: roleColor,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // Name
                    Text(
                      widget.user.name,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),

                    // Job Title
                    Text(
                      widget.user.jobTitle ?? 'Employee',
                      style: GoogleFonts.poppins(
                        color: AppTheme.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),

                    // Email
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.email_outlined, size: 13, color: AppTheme.textTertiary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            widget.user.email,
                            style: GoogleFonts.poppins(color: AppTheme.textTertiary, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Actions (View, Edit, Delete)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: widget.onView,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.textPrimary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            child: Text(
                              'View Profile',
                              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDim,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: IconButton(
                            onPressed: widget.onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            color: AppTheme.textSecondary,
                            tooltip: 'Edit User',
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: IconButton(
                            onPressed: widget.onDelete,
                            icon: const Icon(Icons.delete_outline, size: 16),
                            color: AppTheme.error,
                            tooltip: 'Delete User',
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// USER FORM DIALOG
// ═══════════════════════════════════════════════════════════

class _UserFormDialog extends StatefulWidget {
  final UserEntity? userToEdit;

  const _UserFormDialog({Key? key, this.userToEdit}) : super(key: key);

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _jobTitleCtrl = TextEditingController();
  final _departmentIdCtrl = TextEditingController();
  String _selectedRole = 'TRAINEE';
  List<int> _selectedSupervisorIds = [];
  List<int> _selectedTraineeIds = [];

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  PlatformFile? _selectedImage;

  final List<String> _roles = ['ADMIN', 'SUPERVISOR', 'TRAINEE', 'EMPLOYEE'];

  @override
  void initState() {
    super.initState();
    if (widget.userToEdit != null) {
      _nameCtrl.text = widget.userToEdit!.name;
      _emailCtrl.text = widget.userToEdit!.email;
      _jobTitleCtrl.text = widget.userToEdit!.jobTitle ?? '';
      _departmentIdCtrl.text = widget.userToEdit!.departmentId?.toString() ?? '';
      _selectedSupervisorIds = widget.userToEdit!.supervisors.map((s) => s.id).toList();
      _selectedTraineeIds = widget.userToEdit!.trainees.map((t) => t.id).toList();
      if (_roles.contains(widget.userToEdit!.role)) {
        _selectedRole = widget.userToEdit!.role;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _jobTitleCtrl.dispose();
    _departmentIdCtrl.dispose();
    super.dispose();
  }

  void _pickImage() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      final file = result.files.single;
      if (file.size > 2 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Image must be less than 2MB', style: GoogleFonts.poppins()),
            backgroundColor: AppTheme.error,
          ),
        );
        return;
      }
      setState(() {
        _selectedImage = file;
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<UserProvider>();
    bool success;

    final Map<String, dynamic> data = {
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'role': _selectedRole,
      'jobTitle': _jobTitleCtrl.text.trim(),
    };

    if (_departmentIdCtrl.text.trim().isNotEmpty) {
      data['departmentId'] = int.tryParse(_departmentIdCtrl.text.trim());
    }

    if (_passwordCtrl.text.isNotEmpty) {
      data['password'] = _passwordCtrl.text;
    }

    if (_selectedRole == 'TRAINEE') {
      data['supervisorIds'] = _selectedSupervisorIds;
    } else if (_selectedRole == 'SUPERVISOR') {
      data['traineeIds'] = _selectedTraineeIds;
    }

    try {
      if (widget.userToEdit == null) {
        success = await provider.createUser(data);
        if (success && _selectedImage != null && provider.users.isNotEmpty) {
          final newUserId = provider.users.last.id;
          await provider.uploadProfilePicture(newUserId, _selectedImage!.bytes!, _selectedImage!.name);
        }
      } else {
        success = await provider.updateUser(widget.userToEdit!.id, data);
        if (success && _selectedImage != null) {
          await provider.uploadProfilePicture(widget.userToEdit!.id, _selectedImage!.bytes!, _selectedImage!.name);
        }
      }

      if (mounted) {
        setState(() => _isSubmitting = false);
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.userToEdit == null ? 'User created successfully!' : 'User updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: AppTheme.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.errorMessage ?? 'An error occurred', style: GoogleFonts.poppins()),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: $e', style: GoogleFonts.poppins()),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.userToEdit != null;
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogMaxWidth = screenWidth < 520 ? screenWidth * 0.95 : 480.0;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
      backgroundColor: AppTheme.surface,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth < 520 ? 8 : 40,
        vertical: 24,
      ),
      child: Container(
        constraints: BoxConstraints(maxWidth: dialogMaxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.gradientRed,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit_outlined : Icons.person_add_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditing ? 'Edit User' : 'Create New User',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // ── Form Body ──
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Profile Picture Picker
                      GestureDetector(
                        onTap: _pickImage,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 48,
                              backgroundColor: AppTheme.surfaceDim,
                              backgroundImage: _selectedImage != null
                                  ? MemoryImage(_selectedImage!.bytes!) as ImageProvider
                                  : (widget.userToEdit?.profileImageUrl != null
                                      ? NetworkImage(widget.userToEdit!.profileImageUrl!)
                                      : null),
                              child: _selectedImage == null && widget.userToEdit?.profileImageUrl == null
                                  ? Icon(Icons.person, size: 44, color: AppTheme.textTertiary)
                                  : null,
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: AppTheme.gradientRed,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppTheme.surface, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to upload photo',
                        style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textTertiary),
                      ),
                      const SizedBox(height: 24),

                      _buildTextField(controller: _nameCtrl, label: 'Full Name', icon: Icons.person_outline,
                        validator: (v) => v == null || v.isEmpty ? 'Name is required' : null),
                      const SizedBox(height: 14),
                      _buildTextField(controller: _emailCtrl, label: 'Email Address', icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email is required';
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        }),
                      if (!isEditing) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          style: GoogleFonts.poppins(fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline, color: AppTheme.textTertiary, size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: AppTheme.textTertiary, size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Password is required';
                            if (v.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 14),
                      _buildTextField(controller: _jobTitleCtrl, label: 'Job Title', icon: Icons.work_outline,
                        validator: (v) => v == null || v.isEmpty ? 'Job title is required' : null),
                      const SizedBox(height: 14),
                      _buildTextField(controller: _departmentIdCtrl, label: 'Department ID', icon: Icons.domain,
                        keyboardType: TextInputType.number, validator: (v) => null),
                      const SizedBox(height: 14),

                      // Role Dropdown
                      DropdownButtonFormField<String>(
                        value: _selectedRole,
                        decoration: InputDecoration(
                          labelText: 'Role',
                          prefixIcon: Icon(Icons.admin_panel_settings_outlined, color: AppTheme.textTertiary, size: 20),
                        ),
                        style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontSize: 14),
                        dropdownColor: AppTheme.surface,
                        items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedRole = v);
                        },
                      ),

                      if (_selectedRole == 'TRAINEE') ...[
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Assign Supervisors',
                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 10),
                        Consumer<UserProvider>(
                          builder: (context, provider, child) {
                            final supervisors = provider.users.where((u) => u.role == 'SUPERVISOR').toList();
                            if (supervisors.isEmpty) {
                              return Text('No supervisors available',
                                style: GoogleFonts.poppins(color: AppTheme.textTertiary, fontSize: 13));
                            }
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8, runSpacing: 8,
                                children: supervisors.map((sup) {
                                  final isSelected = _selectedSupervisorIds.contains(sup.id);
                                  return FilterChip(
                                    label: Text(sup.name, style: GoogleFonts.poppins(
                                      color: isSelected ? Colors.white : AppTheme.textPrimary, fontSize: 12)),
                                    selected: isSelected,
                                    selectedColor: AppTheme.primaryRed,
                                    checkmarkColor: Colors.white,
                                    backgroundColor: AppTheme.surfaceDim,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                      side: BorderSide(color: isSelected ? AppTheme.primaryRed : AppTheme.borderLight),
                                    ),
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) { _selectedSupervisorIds.add(sup.id); }
                                        else { _selectedSupervisorIds.remove(sup.id); }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
                      ],

                      if (_selectedRole == 'SUPERVISOR') ...[
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Assign Trainees',
                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 10),
                        Consumer<UserProvider>(
                          builder: (context, provider, child) {
                            final trainees = provider.users.where((u) => u.role == 'TRAINEE').toList();
                            if (trainees.isEmpty) {
                              return Text('No trainees available',
                                style: GoogleFonts.poppins(color: AppTheme.textTertiary, fontSize: 13));
                            }
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8, runSpacing: 8,
                                children: trainees.map((trainee) {
                                  final isSelected = _selectedTraineeIds.contains(trainee.id);
                                  return FilterChip(
                                    label: Text(trainee.name, style: GoogleFonts.poppins(
                                      color: isSelected ? Colors.white : AppTheme.textPrimary, fontSize: 12)),
                                    selected: isSelected,
                                    selectedColor: AppTheme.primaryRed,
                                    checkmarkColor: Colors.white,
                                    backgroundColor: AppTheme.surfaceDim,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                      side: BorderSide(color: isSelected ? AppTheme.primaryRed : AppTheme.borderLight),
                                    ),
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) { _selectedTraineeIds.add(trainee.id); }
                                        else { _selectedTraineeIds.remove(trainee.id); }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // ── Footer ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDim,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTheme.radiusXl)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                      child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text(isEditing ? 'Save Changes' : 'Create User',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.textTertiary, size: 20),
      ),
    );
  }
}
