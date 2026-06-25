import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../memory/presentation/memory_provider.dart';
import '../../../memory/data/models/memory_model.dart';
import 'package:intl/intl.dart';

class MemoryCenterScreen extends ConsumerStatefulWidget {
  const MemoryCenterScreen({super.key});

  @override
  ConsumerState<MemoryCenterScreen> createState() => _MemoryCenterScreenState();
}

class _MemoryCenterScreenState extends ConsumerState<MemoryCenterScreen> {
  MemoryType? _selectedFilter;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(memoryListProvider);

    final filtered = memories.where((m) {
      if (_selectedFilter != null && m.type != _selectedFilter) return false;
      if (_searchQuery.isNotEmpty) {
        return m.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            m.tags.any((t) => t.toLowerCase().contains(_searchQuery.toLowerCase()));
      }
      return true;
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Column(
          children: [
            // App Bar
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16, right: 16, bottom: 12,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.arrow_back_rounded, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Memory Center 🧠',
                      style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text('${filtered.length}', style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary,
                  )),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 10,
                  )],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search memories...',
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            // Filter Chips
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip('All', null),
                  _buildFilterChip('Profile 👤', MemoryType.userProfile),
                  _buildFilterChip('Relationship 💕', MemoryType.relationship),
                  _buildFilterChip('Daily 📅', MemoryType.daily),
                  _buildFilterChip('Emotional 💗', MemoryType.emotional),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Memories List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🧠', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text(
                            'No memories yet',
                            style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Chat with Yuki to create memories!',
                            style: TextStyle(fontSize: 13, color: AppColors.textLight),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final memory = filtered[index];
                        return _buildMemoryCard(memory, index)
                            .animate()
                            .fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 50))
                            .slideY(begin: 0.1);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, MemoryType? type) {
    final isSelected = _selectedFilter == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = type),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.secondary.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildMemoryCard(MemoryModel memory, int index) {
    return Dismissible(
      key: Key(memory.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_rounded, color: AppColors.error),
      ),
      onDismissed: (_) {
        ref.read(memoryListProvider.notifier).deleteMemory(memory.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: GlassDecoration.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _getTypeColor(memory.type).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    memory.type.name,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _getTypeColor(memory.type),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('MMM dd, yyyy').format(memory.createdAt),
                  style: TextStyle(fontSize: 10, color: AppColors.textLight),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              memory.content,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            if (memory.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: memory.tags.take(4).map((tag) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#$tag',
                    style: TextStyle(fontSize: 10, color: AppColors.primary),
                  ),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(MemoryType type) {
    switch (type) {
      case MemoryType.userProfile: return const Color(0xFF6C63FF);
      case MemoryType.relationship: return AppColors.primary;
      case MemoryType.daily: return const Color(0xFF4CAF50);
      case MemoryType.emotional: return const Color(0xFFFF9800);
    }
  }
}
