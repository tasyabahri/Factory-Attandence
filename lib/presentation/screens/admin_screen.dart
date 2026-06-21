import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/themes/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../providers/admin_provider.dart';
import '../widgets/admin_employee_form_dialog.dart';

class AdminScreen extends ConsumerStatefulWidget {
  static const routeName = '/admin';

  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Karyawan'),
            Tab(icon: Icon(Icons.list_alt), text: 'Absensi'),
            Tab(icon: Icon(Icons.analytics), text: 'Statistik'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _EmployeeTab(),
          _AttendanceTab(),
          _StatisticsTab(),
        ],
      ),
    );
  }
}

class _EmployeeTab extends ConsumerWidget {
  const _EmployeeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminEmployeeProvider);

    return Scaffold(
      body: switch (state) {
        AdminEmployeeLoading() => const Center(child: CircularProgressIndicator()),
        AdminEmployeeError(failure: final f) => Center(child: Text('Error: ${f.message}')),
        AdminEmployeeLoaded(employees: final emps) => ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: emps.length,
            itemBuilder: (context, index) {
              final emp = emps[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Text(emp.fullName[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(emp.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${emp.employeeNumber} - ${emp.role.name.toUpperCase()}'),
                  trailing: Icon(
                    emp.isActive ? Icons.check_circle : Icons.cancel,
                    color: emp.isActive ? AppColors.success : AppColors.error,
                  ),
                ),
              );
            },
          ),
      },
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => const AdminEmployeeFormDialog(),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _AttendanceTab extends ConsumerWidget {
  const _AttendanceTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminAttendanceProvider);

    return switch (state) {
      AdminAttendanceLoading() => const Center(child: CircularProgressIndicator()),
      AdminAttendanceError(failure: final f) => Center(child: Text('Error: ${f.message}')),
      AdminAttendanceLoaded(attendances: final atts) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: atts.length,
          itemBuilder: (context, index) {
            final att = atts[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text('ID Karyawan: ${att.employeeId}'),
                subtitle: Text('Tanggal: ${att.date.toShortIndonesianDate}'),
                trailing: Chip(
                  label: Text(att.status.name),
                  backgroundColor: AppColors.primaryLight.withOpacity(0.1),
                ),
              ),
            );
          },
        ),
    };
  }
}

class _StatisticsTab extends ConsumerWidget {
  const _StatisticsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminAttendanceProvider);

    if (state is! AdminAttendanceLoaded) {
      return const Center(child: Text('Data belum tersedia'));
    }

    final atts = state.attendances;
    int hadir = 0;
    int terlambat = 0;
    int absen = 0;

    for (var att in atts) {
      if (att.status.name == 'present') hadir++;
      else if (att.status.name == 'late') terlambat++;
      else if (att.status.name == 'absent') absen++;
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildStatCard('Hadir', hadir, AppColors.success),
          _buildStatCard('Terlambat', terlambat, AppColors.warning),
          _buildStatCard('Absen', absen, AppColors.error),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, child: const Icon(Icons.analytics, color: Colors.white)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(count.toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
