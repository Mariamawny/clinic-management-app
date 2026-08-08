import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ai_center_bloc.dart';
import '../../../../core/services/ai_service.dart';

class AICenterPage extends StatefulWidget {
  const AICenterPage({Key? key}) : super(key: key);

  @override
  State<AICenterPage> createState() => _AICenterPageState();
}

class _AICenterPageState extends State<AICenterPage> {
  final TextEditingController _chatController = TextEditingController();
  final List<Map<String, String>> _messages = [];

  // Controllers for analysis
  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _treatmentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AICenterBloc(AIService()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ClinicOS AI Center'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAIReceptionistSection(),
              const SizedBox(height: 24),
              _buildMedicalRecordAISection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAIReceptionistSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.support_agent, color: Colors.indigo, size: 28),
                const SizedBox(width: 8),
                Text(
                  'AI Receptionist Assistant',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: BlocConsumer<AICenterBloc, AICenterState>(
                listener: (context, state) {
                  if (state is AICenterChatSuccess) {
                    setState(() {
                      _messages.clear();
                      _messages.addAll(state.chatHistory);
                    });
                  }
                },
                builder: (context, state) {
                  if (_messages.isEmpty) {
                    return const Center(child: Text('Start chatting with ClinicOS AI Receptionist'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isUser ? Colors.indigo : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            msg['content'] ?? '',
                            style: TextStyle(color: isUser ? Colors.white : Colors.black87),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: const InputDecoration(
                      hintText: 'Ask AI Receptionist about clinic or bookings...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BlocBuilder<AICenterBloc, AICenterState>(
                  builder: (context, state) {
                    final isLoading = state is AICenterChatLoading;
                    return IconButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_chatController.text.trim().isNotEmpty) {
                                context.read<AICenterBloc>().add(
                                      SendChatMessageEvent(_chatController.text.trim()),
                                    );
                                _chatController.clear();
                              }
                            },
                      icon: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send, color: Colors.indigo),
                    );
                  },
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalRecordAISection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics, color: Colors.teal, size: 28),
                const SizedBox(width: 8),
                Text(
                  'Medical Record Clinical AI',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            TextField(
              controller: _diagnosisController,
              decoration: const InputDecoration(
                labelText: 'Diagnosis (التشخيص)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _symptomsController,
              decoration: const InputDecoration(
                labelText: 'Symptoms (الأعراض - تفصل بفواصل)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _treatmentController,
              decoration: const InputDecoration(
                labelText: 'Treatment Plan (الخطة العلاجية)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: BlocBuilder<AICenterBloc, AICenterState>(
                builder: (context, state) {
                  final isLoading = state is AICenterAnalysisLoading;
                  return ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () {
                            context.read<AICenterBloc>().add(
                                  AnalyzeMedicalRecordEvent(
                                    diagnosis: _diagnosisController.text,
                                    symptoms: _symptomsController.text.split(','),
                                    treatmentPlan: _treatmentController.text,
                                  ),
                                );
                          },
                    icon: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.bolt),
                    label: const Text('Generate AI Clinical Insights'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<AICenterBloc, AICenterState>(
              builder: (context, state) {
                if (state is AICenterAnalysisSuccess) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AI Summary:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                        ),
                        const SizedBox(height: 4),
                        Text(state.summary),
                        const SizedBox(height: 12),
                        const Text(
                          'Clinical Insights & Recommendations:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                        ),
                        const SizedBox(height: 4),
                        ...state.insights.map((ins) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle_outline, size: 18, color: Colors.teal),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(ins)),
                                ],
                              ),
                            )),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
