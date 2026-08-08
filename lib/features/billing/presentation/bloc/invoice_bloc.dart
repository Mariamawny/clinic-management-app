import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/invoice_repository.dart';
import 'invoice_event.dart';
import 'invoice_state.dart';

class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  final InvoiceRepository repository;

  InvoiceBloc({required this.repository}) : super(InvoiceInitial()) {
    on<LoadInvoicesEvent>(_onLoadInvoices);
    on<AddInvoiceEvent>(_onAddInvoice);
    on<UpdateInvoiceEvent>(_onUpdateInvoice);
    on<DeleteInvoiceEvent>(_onDeleteInvoice);
  }

  Future<void> _onLoadInvoices(LoadInvoicesEvent event, Emitter<InvoiceState> emit) async {
    emit(InvoiceLoading());
    try {
      final invoices = await repository.getInvoices();
      emit(InvoiceLoaded(invoices));
    } catch (e) {
      emit(InvoiceError(e.toString()));
    }
  }

  Future<void> _onAddInvoice(AddInvoiceEvent event, Emitter<InvoiceState> emit) async {
    try {
      await repository.addInvoice(event.invoice);
      final invoices = await repository.getInvoices();
      emit(InvoiceLoaded(invoices));
    } catch (e) {
      emit(InvoiceError(e.toString()));
    }
  }

  Future<void> _onUpdateInvoice(UpdateInvoiceEvent event, Emitter<InvoiceState> emit) async {
    try {
      await repository.updateInvoice(event.invoice);
      final invoices = await repository.getInvoices();
      emit(InvoiceLoaded(invoices));
    } catch (e) {
      emit(InvoiceError(e.toString()));
    }
  }

  Future<void> _onDeleteInvoice(DeleteInvoiceEvent event, Emitter<InvoiceState> emit) async {
    try {
      await repository.deleteInvoice(event.id);
      final invoices = await repository.getInvoices();
      emit(InvoiceLoaded(invoices));
    } catch (e) {
      emit(InvoiceError(e.toString()));
    }
  }
}
