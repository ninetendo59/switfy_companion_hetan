import 'package:flutter/material.dart';

class ProjectsScreen extends StatefulWidget {
  final List<dynamic> projects;

  const ProjectsScreen({super.key, required this.projects});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  late List<dynamic> _filteredProjects;
  String _selectedFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredProjects = widget.projects;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // handle filter chip tap and refresh the list
  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      _filteredProjects = _computeFilteredProjects();
    });
  }

  // compute filtered projects based on current filter and search
  List<dynamic> _computeFilteredProjects() {
    List<dynamic> filtered = widget.projects;

    // apply status filter based on selected category
    if (_selectedFilter != 'all') {
      filtered = filtered.where((project) {
        final status = project['status'] ?? 'unknown';
        final isValidated = project['validated?'] ?? false;
        final projectName = (project['project']['name'] as String)
            .toLowerCase();

        switch (_selectedFilter) {
          case 'exam_piscine':
            // piscine exams or c pool exams only
            return ((projectName.contains('piscine') ||
                    projectName.contains('c pool')) &&
                projectName.contains('exam'));
          case 'exam_rank':
            // ranked exams, exclude piscine and c pool
            return projectName.contains('rank') &&
                projectName.contains('exam') &&
                !projectName.contains('piscine') &&
                !projectName.contains('c pool');
          case 'finished_piscine':
            // c piscine/pool finished projects (validated), exclude exams
            return ((projectName.contains('c piscine') &&
                        !projectName.contains('exam')) ||
                    (projectName.contains('c pool') &&
                        !projectName.contains('exam'))) ||
                projectName.contains('rush') ||
                projectName.contains('piscine shell') &&
                    status == 'finished' &&
                    isValidated &&
                    !projectName.contains('exam');
          case 'finished_cursus':
            // 42cursus finished projects (validated)
            return !(projectName.contains('c piscine') ||
                    projectName.contains('c pool')) &&
                status == 'finished' &&
                isValidated &&
                !projectName.contains('exam') &&
                !projectName.contains('rank');
          case 'active_cursus':
            // 42cursus in progress projects
            return !(projectName.contains('piscine') ||
                    projectName.contains('c pool')) &&
                status == 'in_progress' &&
                !projectName.contains('exam') &&
                !projectName.contains('rank');
          default:
            return true;
        }
      }).toList();
    }

    // apply search query filter on top of status filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((project) {
        final projName = (project['project']['name'] as String).toLowerCase();
        return projName.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  // handle search input changes and update list
  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _filteredProjects = _computeFilteredProjects();
    });
  }

  // get color for project status icon and badge
  Color _getStatusColor(String status, bool isValidated) {
    if (status == 'finished') {
      return isValidated ? Colors.green : Colors.red;
    } else if (status == 'in_progress') {
      return Colors.blue;
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Projects'), elevation: 0),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                _buildFilterChip('Exam (Piscine)', 'exam_piscine'),
                _buildFilterChip('Exam (Rank)', 'exam_rank'),
                _buildFilterChip('Finished Piscine', 'finished_piscine'),
                _buildFilterChip('Finished Cursus', 'finished_cursus'),
                _buildFilterChip('Active Cursus', 'active_cursus'),
              ].expand((widget) => [widget, const SizedBox(width: 8)]).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Projects List
          Expanded(
            child: _filteredProjects.isEmpty
                ? Center(
                    child: Text(
                      'No projects found',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: _filteredProjects.length,
                    itemBuilder: (context, index) {
                      final project = _filteredProjects[index];
                      final projName = project['project']['name'] ?? 'Unknown';
                      final status = project['status'] ?? 'Unknown';
                      final isValidated = project['validated?'] ?? false;
                      final statusColor = _getStatusColor(status, isValidated);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isValidated ? Icons.check_circle : Icons.pending,
                              color: statusColor,
                            ),
                          ),
                          title: Text(
                            projName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${status.replaceAll('_', ' ')}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (isValidated)
                                const Padding(
                                  padding: EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    'Validated ✓',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          trailing: Icon(
                            statusColor == Colors.green
                                ? Icons.check_circle
                                : statusColor == Colors.red
                                ? Icons.cancel
                                : statusColor == Colors.blue
                                ? Icons.schedule
                                : Icons.help,
                            color: statusColor,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // build a single filter chip widget for category selection
  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _applyFilter(value),
      backgroundColor: Colors.grey.shade800,
      selectedColor: Colors.blue.shade600,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey.shade300,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }
}
