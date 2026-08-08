import 'package:equatable/equatable.dart';
import '../../data/models/invoice_model.dart';

abstract class InvoiceEvent extends Equatable {
  const InvoiceEvent();

  @override
  List<Object> get props => [];
}

class LoadInvoicesEvent extends InvoiceEvent {}

class AddInvoiceEvent extends InvoiceEvent {
  final InvoiceModel invoice;

  const AddInvoiceEvent(this.invoice);

  @override
  List<Object> get props => [invoice];
}

class UpdateInvoiceEvent extends InvoiceEvent {
  final InvoiceModel invoice;

  const UpdateInvoiceEvent(this.invoice);

  @override
  List<Object> get props => [invoice];
}

class DeleteInvoiceEvent extends InvoiceEvent {
  final String id;

  const DeleteInvoiceEvent(this.id);

  @override
  List<Object> get props => [id];
}
