import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../../../../core/di/dependency_injection.dart';
import '../bloc/invoice_bloc.dart';
import '../bloc/invoice_event.dart';
import '../bloc/invoice_state.dart';
import '../../data/models/invoice_model.dart';
import 'package:intl/intl.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({Key? key}) : super(key: key);

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<InvoiceBloc>()..add(LoadInvoicesEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الفواتير والمالية • Billing & Finance'),
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.add_card, color: Colors.indigo, size: 28),
                onPressed: () => _showCreateInvoiceDialog(context),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Row
              BlocBuilder<InvoiceBloc, InvoiceState>(
                builder: (context, state) {
                  double totalEarned = 0.0;
                  double totalOutstanding = 0.0;
                  int invoiceCount = 0;

                  if (state is InvoiceLoaded) {
                    invoiceCount = state.invoices.length;
                    for (var inv in state.invoices) {
                      totalEarned += inv.paidAmount;
                      totalOutstanding += inv.dueAmount;
                    }
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          'إجمالي المحصل / Paid',
                          '${totalEarned.toStringAsFixed(1)} SAR',
                          Icons.check_circle_outline,
                          const Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          'المستحقات / Due',
                          '${totalOutstanding.toStringAsFixed(1)} SAR',
                          Icons.hourglass_empty,
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          'الفواتير / Total',
                          '$invoiceCount',
                          Icons.receipt_long,
                          Colors.indigo,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Paid', 'Pending'].map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(
                          filter == 'All'
                              ? 'الكل (All)'
                              : filter == 'Paid'
                                  ? 'مدفوعة (Paid)'
                                  : 'معلقة (Pending)',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Colors.indigo,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              // Invoices list
              Expanded(
                child: BlocBuilder<InvoiceBloc, InvoiceState>(
                  builder: (context, state) {
                    if (state is InvoiceLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is InvoiceError) {
                      return Center(child: Text('Error: ${state.message}'));
                    } else if (state is InvoiceLoaded) {
                      final filtered = state.invoices.where((inv) {
                        if (_selectedFilter == 'All') return true;
                        return inv.status.toLowerCase() == _selectedFilter.toLowerCase();
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.payment_outlined, size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              Text(
                                'لا توجد فواتير مطابقة لخياراتك',
                                style: TextStyle(color: Colors.grey[600], fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final invoice = filtered[index];
                          final formattedDate = DateFormat('yyyy-MM-dd').format(invoice.date);
                          final isPaid = invoice.status.toLowerCase() == 'paid';
                          final statusColor = isPaid ? const Color(0xFF10B981) : Colors.orange;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: PremiumCard(
                              onTap: () => _showInvoiceDetails(context, invoice),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: statusColor.withOpacity(0.1),
                                    child: Icon(
                                      isPaid ? Icons.check : Icons.hourglass_bottom,
                                      color: statusColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          invoice.patientName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          invoice.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formattedDate,
                                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${invoice.totalAmount.toStringAsFixed(1)} SAR',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isPaid ? 'مدفوعة' : 'متبقي ${invoice.dueAmount.toStringAsFixed(1)}',
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }

  void _showInvoiceDetails(BuildContext context, InvoiceModel invoice) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تفاصيل الفاتورة',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  )
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              _buildDetailRow('المريض', invoice.patientName),
              _buildDetailRow('التاريخ', DateFormat('yyyy-MM-dd').format(invoice.date)),
              _buildDetailRow('البيان / الخدمة', invoice.description),
              _buildDetailRow('إجمالي المبلغ', '${invoice.totalAmount} SAR'),
              _buildDetailRow('المبلغ المدفوع', '${invoice.paidAmount} SAR'),
              _buildDetailRow('المتبقي', '${invoice.dueAmount} SAR'),
              _buildDetailRow('الحالة', invoice.status == 'Paid' ? 'مدفوعة كاملة' : 'معلقة / دفع جزئي'),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  void _showCreateInvoiceDialog(BuildContext parentContext) {
    final nameController = TextEditingController();
    final totalController = TextEditingController();
    final paidController = TextEditingController();
    final descController = TextEditingController();
    String selectedStatus = 'Pending';

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('إنشاء فاتورة جديدة • Create Invoice'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم المريض / Patient Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'البيان / Description'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: totalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'إجمالي المبلغ / Total Amount (SAR)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: paidController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'المبلغ المدفوع / Paid Amount (SAR)'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  items: ['Paid', 'Pending'].map((s) {
                    return DropdownMenuItem(value: s, child: Text(s == 'Paid' ? 'Paid (مدفوع)' : 'Pending (معلق)'));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) selectedStatus = val;
                  },
                  decoration: const InputDecoration(labelText: 'الحالة / Status'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء / Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final patientName = nameController.text.trim();
                final totalStr = totalController.text.trim();
                final paidStr = paidController.text.trim();
                final desc = descController.text.trim();

                if (patientName.isNotEmpty && totalStr.isNotEmpty && paidStr.isNotEmpty) {
                  final total = double.tryParse(totalStr) ?? 0.0;
                  final paid = double.tryParse(paidStr) ?? 0.0;

                  final newInvoice = InvoiceModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    patientName: patientName,
                    date: DateTime.now(),
                    totalAmount: total,
                    paidAmount: paid,
                    status: selectedStatus,
                    description: desc.isNotEmpty ? desc : 'خدمات طبية عامة',
                  );

                  parentContext.read<InvoiceBloc>().add(AddInvoiceEvent(newInvoice));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('حفظ / Save'),
            )
          ],
        );
      },
    );
  }
}
