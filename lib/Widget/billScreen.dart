import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:karatemodal/Utility/Api.dart';
import 'package:number_to_words/number_to_words.dart';
import '../Modal/feeReciptModal.dart';
import '../Utility/PdfGanreterform.dart';

class BillScreen extends StatelessWidget {
  final FeeReceipt receipt;

  const BillScreen({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final student = receipt.student;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F8),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: const Text(
          "💰Fee Receipt",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => generatePdfReceipt(receipt), // ← Function Call
        backgroundColor: Colors.red,
        icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
        label: const Text(
          "Send Bill",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 5,
      ),


      /// ***********************************************************

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 8),
        child: Card(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // ------------ HEADER ------------
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/img/logo.png', height: 60),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Funakoshi Shotokan Karate-Do Association',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'PRESIDENT - Shihan Ganesh A. Margaje',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 10,fontWeight: FontWeight.w500,color: Colors.grey[800]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                // const Divider(color: Colors.grey,),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6,vertical: 2),
                  child: Text(
                    'HEAD-OFFICE: B-102, Kailash Bhavan CHS Ltd,Plot No -39, Sector-4, Kharghar, Navi Mumbai.',
                    style: TextStyle(fontSize: 11,fontWeight: FontWeight.w500,color: Colors.grey[700]),
                  ),
                ),

                const Divider(color: Colors.grey,),

                const SizedBox(height: 24),

                // ------------ STUDENT IMAGE WITH ERROR HANDLING ------------
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    "${Api.imgUrl}${student.image}",
                    height: 120,
                    width: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 120,
                      width: 110,
                      color: Colors.grey[300],
                      child: const Icon(Icons.person, size: 60, color: Colors.grey),
                    ),
                  ),
                ),


                const SizedBox(height: 16),

                // ------------ STUDENT DETAILS (in Rows with icons) ------------
                Column(
                  children: [
                    infoRow(Icons.receipt_long, 'Receipt No.', receipt.receiptId),
                    infoRow(Icons.calendar_today, 'Date', DateFormat('dd-MMM-yyyy').format(DateTime.parse(receipt.paymentDate))),
                    infoRow(Icons.badge, 'Enroll No.', student.enrollNo.toString()),
                    infoRow(Icons.person, 'Student Name', '${student.name} ${student.surname}'),
                    infoRow(Icons.account_box, 'Father\'s Name', student.fatherName),
                    infoRow(Icons.school, 'Branch', student.branchName),
                    infoRow(Icons.workspace_premium, 'Belt', student.beltName),
                    infoRow(Icons.menu_book, 'Qualification', student.qualification),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(thickness: 1),

                // ------------ FEE + SUMMARY COMBINED TABLE ------------
                Table(
                  border: TableBorder.all(color: Colors.grey.shade400),
                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(5),
                  },
                  children: [
                    sectionHeader('Fee Details'),
                    tableRow('Fee Type', '${receipt.monthsPaid}-Month${receipt.monthsPaid > 1 ? 's' : ''}'),
                    tableRow('Particular', getPaidMonths(receipt.startDate, receipt.monthsPaid)),
                    tableRow('Valid Till', DateFormat('dd-MMM-yyyy').format(DateTime.parse(receipt.endDate))),
                    tableRow('Amount', '₹${receipt.originalFee.toStringAsFixed(0)}'),
                    tableRow('Pay Mode', receipt.paymentMode),
                    sectionHeader('Summary'),
                    tableRow('Late Fee', '₹0'),
                    tableRow('Discount', '₹${receipt.discount.toStringAsFixed(0)}'),
                    tableRow('Total Paid', '₹${receipt.paidAmount.toStringAsFixed(0)}', isBold: true),
                    tableRow(
                      'Total Paid In Words',
                      '${convertToWords(receipt.paidAmount.toInt())}Rupees only.'.toUpperCase(),
                      isBold: true,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ------------ NOTES ------------
                const Text(
                  '* If the cheque gets bounced, a penalty of Rs.500 will be charged.\n'
                      '* All receipts are valid after successful transactions only.\n'
                      '* Goods once sold cannot be taken back or exchanged.',
                  style: TextStyle(fontSize: 10),
                ),

                const SizedBox(height: 30),

                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Receiver Signature',style: TextStyle(color: Colors.grey[800],fontWeight: FontWeight.w600,fontSize: 12)),
                      const SizedBox(height: 20),
                      Text('(DOJO CHIEF INSTRUCTOR)',style: TextStyle(color: Colors.grey[800],fontWeight: FontWeight.w600,fontSize: 12),),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                const SizedBox(height: 30,)

              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Student info row with icon
  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.redAccent),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey[900],fontSize: 14,fontWeight: FontWeight.w600)),
          Expanded(child: Text(value,style: TextStyle(color: Colors.grey[700],fontSize: 14,fontWeight: FontWeight.w500),)),
        ],
      ),
    );
  }

  /// Section header row in table
  TableRow sectionHeader(String title) {
    return TableRow(
      decoration: const BoxDecoration(color: Color(0xFFE0E0E0)),
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox.shrink(),
      ],
    );
  }

  /// Table row with optional bold value
  TableRow tableRow(String label, String value, {bool isBold = false}) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            value,
            style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
        ),
      ],
    );
  }

  String convertToWords(int number) {
    return NumberToWord().convert('en-in', number);
  }

/// ***********************************************************


  String getPaidMonths(String startDateStr, int monthsPaid) {
    DateTime startDate = DateTime.parse(startDateStr);
    List<String> monthNames = [];

    for (int i = 0; i < monthsPaid; i++) {
      DateTime month = DateTime(startDate.year, startDate.month + i);
      monthNames.add(DateFormat('MMMM yyyy').format(month));
    }

    return monthNames.join(', ');
  }


  /// *****************************************************

}
