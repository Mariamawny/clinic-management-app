import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../models/invoice_model.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final FirebaseFirestore _firestore;

  // Local static fallback cache
  static final List<InvoiceModel> _localInvoices = [
    InvoiceModel(
      id: 'inv_1',
      patientName: 'أحمد محمود',
      date: DateTime.now().subtract(const Duration(days: 5)),
      totalAmount: 350.0,
      paidAmount: 350.0,
      status: 'Paid',
      description: 'كشف عام + فحص ضغط الدم والأوعية الدموية.',
    ),
    InvoiceModel(
      id: 'inv_2',
      patientName: 'سارة خالد',
      date: DateTime.now().subtract(const Duration(days: 12)),
      totalAmount: 1250.0,
      paidAmount: 500.0,
      status: 'Pending',
      description: 'تحاليل السكري الكاملة + جهاز فحص نسبة السكر في الدم.',
    ),
    InvoiceModel(
      id: 'inv_3',
      patientName: 'محمد العتيبي',
      date: DateTime.now().subtract(const Duration(days: 2)),
      totalAmount: 450.0,
      paidAmount: 0.0,
      status: 'Pending',
      description: 'جلسة استنشاق ورذاذ + كشف صدرية وجهاز التنفس.',
    ),
  ];

  InvoiceRepositoryImpl(this._firestore);

  @override
  Future<List<InvoiceModel>> getInvoices() async {
    try {
      final snapshot = await _firestore.collection('invoices').get();
      if (snapshot.docs.isEmpty) {
        return _localInvoices;
      }
      return snapshot.docs
          .map((doc) => InvoiceModel.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      // Offline fallback
      return _localInvoices;
    }
  }

  @override
  Future<void> addInvoice(InvoiceModel invoice) async {
    try {
      final ref = await _firestore.collection('invoices').add(invoice.toJson());
      final newInvoice = InvoiceModel(
        id: ref.id,
        patientName: invoice.patientName,
        date: invoice.date,
        totalAmount: invoice.totalAmount,
        paidAmount: invoice.paidAmount,
        status: invoice.status,
        description: invoice.description,
      );
      _localInvoices.add(newInvoice);
    } catch (e) {
      // Local fallback
      _localInvoices.add(invoice);
    }
  }

  @override
  Future<void> updateInvoice(InvoiceModel invoice) async {
    try {
      await _firestore.collection('invoices').doc(invoice.id).update(invoice.toJson());
      final index = _localInvoices.indexWhere((i) => i.id == invoice.id);
      if (index != -1) {
        _localInvoices[index] = invoice;
      }
    } catch (e) {
      final index = _localInvoices.indexWhere((i) => i.id == invoice.id);
      if (index != -1) {
        _localInvoices[index] = invoice;
      }
    }
  }

  @override
  Future<void> deleteInvoice(String id) async {
    try {
      await _firestore.collection('invoices').doc(id).delete();
      _localInvoices.removeWhere((i) => i.id == id);
    } catch (e) {
      _localInvoices.removeWhere((i) => i.id == id);
    }
  }
}
