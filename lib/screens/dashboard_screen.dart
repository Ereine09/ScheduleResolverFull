import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:schedule_resolver/screens/task_input_screen.dart';
import 'package:intl/intl.dart';
import '../providers/schedule_provider.dart';
import '../services/ai_schedule_service.dart';
import '../models/task_model.dart';
import 'recommendation_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    // Gagamitin natin ang Consumer sa loob para sa AI updates
    final sortedTasks = List<TaskModel>.from(scheduleProvider.tasks);

    sortedTasks.sort((a, b) {
      int dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;

      if (a.startTime.hour != b.startTime.hour) {
        return a.startTime.hour.compareTo(b.startTime.hour);
      }
      return a.startTime.minute.compareTo(b.startTime.minute);
    });

    return Scaffold(
      appBar: AppBar(
          title: const Text('Schedule Resolver'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- TOP AI RECOMMENDATION BANNER (Updated with Consumer) ---
            Consumer<AiScheduleService>(
              builder: (context, aiService, child) {
                if (aiService.currentAnalysis == null) {
                  return const SizedBox.shrink(); // Tago ang banner kung wala pang analysis
                }
                return Card(
                  elevation: 4,
                  color: Colors.green.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.green.shade300),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.auto_awesome, color: Colors.green),
                    title: const Text(
                      'AI Recommendation Ready!',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white
                      ),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RecommendationScreen())
                      ),
                      child: const Text('View'),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // --- TASK LIST ---
            Expanded(
              child: sortedTasks.isEmpty
                  ? const Center(child: Text('No tasks added yet'))
                  : ListView.builder(
                itemCount: sortedTasks.length,
                itemBuilder: (context, index) {
                  final task = sortedTasks[index];
                  String formattedDate = DateFormat.yMMMd().format(task.date);

                  return Card(
                    child: ListTile(
                      title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          "$formattedDate\n${task.category} • ${task.startTime.format(context)} - ${task.endTime.format(context)}"
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => scheduleProvider.removeTask(task.id)
                      ),
                    ),
                  );
                },
              ),
            ),

            // --- RESOLVE BUTTON (Updated with Consumer) ---
            Consumer<AiScheduleService>(
              builder: (context, aiService, child) {
                if (sortedTasks.isEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: aiService.isLoading
                        ? null
                        : () => aiService.analyzeSchedule(scheduleProvider.tasks),
                    child: aiService.isLoading
                        ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                    )
                        : const Text('Resolve With AI'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskInputScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}