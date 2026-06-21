import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/themes/app_colors.dart';
import '../../core/utils/validator.dart';
import '../../domain/entities/employee_entity.dart';
import '../providers/admin_provider.dart';

class AdminEmployeeFormDialog extends ConsumerStatefulWidget {
  const AdminEmployeeFormDialog({super.key});

  @override
  ConsumerState<AdminEmployeeFormDialog> createState() => _AdminEmployeeFormDialogState();
}

class _AdminEmployeeFormDialogState extends ConsumerState<AdminEmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  EmployeeRole _selectedRole = EmployeeRole.operator;
  
  bool _isLoading = false;

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    final newEmployee = EmployeeEntity(
      id: '', // Will be generated
      employeeNumber: _idController.text.trim(),
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: _selectedRole,
      departmentId: 'dept-default', // Default for now
      shiftId: 'shift-default', // Default for now
      isActive: true,
    );

    try {
      await ref.read(adminEmployeeProvider.notifier).createEmployee(
        employee: newEmployee,
        password: _passwordController.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Karyawan Baru'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(labelText: 'ID Karyawan (Mis. EMP-004)'),
                validator: AppValidator.employeeId,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (val) => AppValidator.required(val, fieldName: 'Nama'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Email wajib diisi';
                  if (!val.contains('@')) return 'Format email salah';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: AppValidator.password,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<EmployeeRole>(
                value: _selectedRole,
                decoration: const InputDecoration(labelText: 'Role Karyawan'),
                items: EmployeeRole.values.map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRole = val);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator() : const Text('Simpan'),
        ),
      ],
    );
  }
}
