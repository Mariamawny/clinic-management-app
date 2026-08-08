import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/ai_service.dart';

// Events
abstract class AICenterEvent {}

class SendChatMessageEvent extends AICenterEvent {
  final String message;
  SendChatMessageEvent(this.message);
}

class AnalyzeMedicalRecordEvent extends AICenterEvent {
  final String diagnosis;
  final List<String> symptoms;
  final String treatmentPlan;

  AnalyzeMedicalRecordEvent({
    required this.diagnosis,
    required this.symptoms,
    required this.treatmentPlan,
  });
}

// States
abstract class AICenterState {}

class AICenterInitial extends AICenterState {}

class AICenterChatLoading extends AICenterState {}
class AICenterChatSuccess extends AICenterState {
  final List<Map<String, String>> chatHistory;
  AICenterChatSuccess(this.chatHistory);
}

class AICenterAnalysisLoading extends AICenterState {}
class AICenterAnalysisSuccess extends AICenterState {
  final String summary;
  final List<String> insights;

  AICenterAnalysisSuccess({required this.summary, required this.insights});
}

class AICenterFailure extends AICenterState {
  final String error;
  AICenterFailure(this.error);
}

// Bloc
class AICenterBloc extends Bloc<AICenterEvent, AICenterState> {
  final AIService _aiService;
  final List<Map<String, String>> _chatHistory = [];

  AICenterBloc(this._aiService) : super(AICenterInitial()) {
    on<SendChatMessageEvent>((event, emit) async {
      emit(AICenterChatLoading());
      _chatHistory.add({'role': 'user', 'content': event.message});
      
      final reply = await _aiService.chatWithReceptionist(event.message, _chatHistory);
      
      _chatHistory.add({'role': 'assistant', 'content': reply});
      emit(AICenterChatSuccess(List.from(_chatHistory)));
    });

    on<AnalyzeMedicalRecordEvent>((event, emit) async {
      emit(AICenterAnalysisLoading());
      final result = await _aiService.generateMedicalInsights(
        diagnosis: event.diagnosis,
        symptoms: event.symptoms,
        treatmentPlan: event.treatmentPlan,
      );
      
      final summary = result['summary'] ?? 'No summary generated.';
      final insights = List<String>.from(result['insights'] ?? []);
      
      emit(AICenterAnalysisSuccess(summary: summary, insights: insights));
    });
  }
}
