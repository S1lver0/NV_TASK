import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'project_form_screen.dart';
import 'project_tasks_screen.dart';
import 'user_form_screen.dart';
import 'user_management_screen.dart';
import 'login_screen.dart';

class BossHomeScreen extends StatefulWidget {
  const BossHomeScreen({super.key});

  @override
  State<BossHomeScreen> createState() => _BossHomeScreenState();
}

class _BossHomeScreenState extends State<BossHomeScreen> {
  List<dynamic> projects = [];
  bool isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final data = await ApiService.getProjects();
      if (mounted) {
        setState(() {
          projects = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        actions: [
          if (_selectedIndex == 1)
            IconButton(
              icon: const Icon(Icons.person_add),
              onPressed: _createUser,
              tooltip: 'Agregar Usuario',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshCurrentView,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Proyectos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Usuarios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'Proyectos';
      case 1: return 'Usuarios';
      case 2: return 'Dashboard';
      case 3: return 'Perfil';
      default: return 'NV Tasks';
    }
  }

  Widget? _buildFloatingActionButton() {
    switch (_selectedIndex) {
      case 0:
        return FloatingActionButton(
          onPressed: _createProject,
          backgroundColor: Colors.blue[600],
          child: const Icon(Icons.add),
          tooltip: 'Nuevo Proyecto',
        );
      case 1:
        return FloatingActionButton(
          onPressed: _createUser,
          backgroundColor: Colors.green[600],
          child: const Icon(Icons.person_add),
          tooltip: 'Nuevo Usuario',
        );
      default:
        return null;
    }
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildProjectsList();
      case 1:
        return const UserManagementScreen();
      case 2:
        return _buildDashboard();
      case 3:
        return _buildEnhancedProfile();
      default:
        return _buildProjectsList();
    }
  }

  Widget _buildProjectsList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (projects.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadProjects,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay proyectos',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Toca el botón + para crear tu primer proyecto',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProjects,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: projects.length,
        itemBuilder: (context, index) {
          final project = projects[index];
          final totalTasks = int.tryParse(project['total_tareas']?.toString() ?? '0') ?? 0;
          final completedTasks = int.tryParse(project['tareas_completadas']?.toString() ?? '0') ?? 0;
          final progress = totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: () => _openProject(project),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            project['nombre'] ?? 'Sin nombre',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${(progress * 100).toInt()}%',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (project['descripcion'] != null && project['descripcion'] != '')
                      Text(
                        project['descripcion'],
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.task, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '$completedTasks de $totalTasks completadas',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        if (project['fecha_fin'] != null)
                          Row(
                            children: [
                              Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                project['fecha_fin'],
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[600]!),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDashboard() {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        ApiService.getProjects(),
        ApiService.getUsers(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final allProjects = snapshot.data?[0] ?? [];
        final allUsers = snapshot.data?[1] ?? [];
        final workers = allUsers.where((u) => u['rol'] == 'Trabajador').toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Resumen General',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              
              // Stats Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard(
                    'Proyectos Activos',
                    '${allProjects.length}',
                    Icons.folder,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Trabajadores',
                    '${workers.length}',
                    Icons.people,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Total Usuarios',
                    '${allUsers.length}',
                    Icons.person,
                    Colors.orange,
                  ),
                  _buildStatCard(
                    'Completado',
                    '${_calculateOverallProgress(allProjects)}%',
                    Icons.check_circle,
                    Colors.purple,
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Recent Projects
              const Text(
                'Proyectos Recientes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              
              ...allProjects.take(3).map((project) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.folder, color: Colors.blue),
                  title: Text(project['nombre'] ?? 'Sin nombre'),
                  subtitle: Text(project['descripcion'] ?? 'Sin descripción'),
                  trailing: Text('${_calculateProjectProgress(project)}%'),
                  onTap: () => _openProject(project),
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnhancedProfile() {
    return FutureBuilder<Map<String, dynamic>?>(
      future: AuthService.getUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = snapshot.data;
        if (user == null) {
          return const Center(child: Text('Error al cargar perfil'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Profile Header
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.blue[100],
                            child: Text(
                              user['nombre']?.substring(0, 1).toUpperCase() ?? 'U',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user['nombre'] ?? 'Usuario',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['correo'] ?? '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue[600]!, Colors.blue[400]!],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.admin_panel_settings, color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              user['rol'] ?? 'Jefe',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),

              // Quick Stats
              FutureBuilder<List<dynamic>>(
                future: ApiService.getProjects(),
                builder: (context, projectSnapshot) {
                  if (projectSnapshot.hasData) {
                    return _buildQuickStats(projectSnapshot.data!);
                  }
                  return const SizedBox.shrink();
                },
              ),

              const SizedBox(height: 20),

            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickStats(List<dynamic> projects) {
    final totalTasks = projects.fold<int>(0, (sum, project) {
      return sum + (int.tryParse(project['total_tareas']?.toString() ?? '0') ?? 0);
    });
    
    final completedTasks = projects.fold<int>(0, (sum, project) {
      return sum + (int.tryParse(project['tareas_completadas']?.toString() ?? '0') ?? 0);
    });

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Mis Proyectos',
          '${projects.length}',
          Icons.folder,
          Colors.blue,
        ),
        _buildStatCard(
          'Total Tareas',
          '$totalTasks',
          Icons.task,
          Colors.green,
        ),
        _buildStatCard(
          'Completadas',
          '$completedTasks',
          Icons.check_circle,
          Colors.orange,
        ),
        _buildStatCard(
          'Pendientes',
          '${totalTasks - completedTasks}',
          Icons.hourglass_empty,
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCards() {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.edit, color: Colors.blue),
            title: const Text('Editar Perfil'),
            subtitle: const Text('Actualizar información personal'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _editProfile,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.people, color: Colors.green),
            title: const Text('Gestionar Usuarios'),
            subtitle: const Text('Crear y editar usuarios'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => setState(() => _selectedIndex = 1),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión'),
            subtitle: const Text('Salir de la aplicación'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _logout,
          ),
        ),
      ],
    );
  }

  int _calculateOverallProgress(List<dynamic> projects) {
    if (projects.isEmpty) return 0;
    
    int totalTasks = 0;
    int completedTasks = 0;
    
    for (final project in projects) {
      totalTasks += int.tryParse(project['total_tareas']?.toString() ?? '0') ?? 0;
      completedTasks += int.tryParse(project['tareas_completadas']?.toString() ?? '0') ?? 0;
    }
    
    return totalTasks > 0 ? ((completedTasks / totalTasks) * 100).round() : 0;
  }

  int _calculateProjectProgress(Map<String, dynamic> project) {
    final total = int.tryParse(project['total_tareas']?.toString() ?? '0') ?? 0;
    final completed = int.tryParse(project['tareas_completadas']?.toString() ?? '0') ?? 0;
    return total > 0 ? ((completed / total) * 100).round() : 0;
  }

  void _refreshCurrentView() {
    switch (_selectedIndex) {
      case 0:
        _loadProjects();
        break;
      case 1:
        setState(() {}); // UserManagementScreen se refresca automáticamente
        break;
      default:
        setState(() {});
        break;
    }
  }

  void _createProject() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProjectFormScreen()),
    );
    if (result == true) {
      _loadProjects();
    }
  }

  void _createUser() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UserFormScreen()),
    );
    if (result == true) {
      setState(() {}); // Refresh users list
    }
  }

  void _editProfile() async {
    final user = await AuthService.getUser();
    if (user != null) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserFormScreen(user: user),
        ),
      );
      if (result == true) {
        setState(() {});
      }
    }
  }

  void _openProject(Map<String, dynamic> project) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectTasksScreen(project: project),
      ),
    ).then((_) => _loadProjects());
  }

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }
}