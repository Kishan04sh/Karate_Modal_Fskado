import 'package:intl/intl.dart';
import 'package:number_to_words/number_to_words.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../Modal/feeReciptModal.dart';
import '../Modal/studentModal.dart';
import '../Utility/AppSnackbar.dart';
import '../Utility/LoaderUtils.dart';
import 'Api.dart';
import 'package:http/http.dart' as http;


/// **************************************************** exam foram

Future<void> generateAndShareKyuExamPdf(Student student) async {
  try {
    showLoader(title: "Generating PDF...", message: "Preparing your KYU Exam Form...");

    final pdf = pw.Document();

    // Load images
    final bgBytes = (await rootBundle.load('assets/img/img.png')).buffer.asUint8List();
    final logoBytes = (await rootBundle.load('assets/img/logo.png')).buffer.asUint8List();
    final studentImageBytes = (await NetworkAssetBundle(Uri.parse('${Api.imgUrl}${student.studentPhoto}')).load('')).buffer.asUint8List();

    final bgImage = pw.MemoryImage(bgBytes);
    final logoImage = pw.MemoryImage(logoBytes);
    final studentImage = pw.MemoryImage(studentImageBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(15),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 2),
            ),
            child: pw.Stack(
              children: [
                pw.Positioned.fill(
                  child: pw.Image(bgImage, fit: pw.BoxFit.cover,),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(20),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Image(logoImage, width: 65),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.center,
                              children: [
                                pw.Text(
                                  'FUNAKOSHI SHOTOKAN KARATE-DO ASSOCIATION',
                                  style: pw.TextStyle(
                                    fontSize: 14,
                                    color: PdfColors.red800,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                  textAlign: pw.TextAlign.center,
                                ),

                                pw.Text(
                                  'Registration No: G.B.B.S.D. 1944 / 2014 / F-66215 / MUMBAI / MAHARASHTRA',
                                  style: const pw.TextStyle(fontSize: 8),
                                  textAlign: pw.TextAlign.center,
                                ),

                                pw.Text(
                                  'HEAD OFFICE: B-102, Kailash Bhavan CHS Ltd, Plot No-39, Sector-4, Kharghar, Navi Mumbai-410210',
                                  style: const pw.TextStyle(fontSize: 8),
                                  textAlign: pw.TextAlign.center,
                                ),

                                pw.SizedBox(height: 5),


                                pw.Row(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                                  children: [
                                    pw.Text('Shihan Ganesh A. Margaje\nPRESIDENT', style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
                                    pw.Text('Sankashti Margaje\nTECHNICAL DIRECTOR', style: pw.TextStyle(fontSize: 7,fontWeight: pw.FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      pw.Divider(color: PdfColors.grey,),

                      pw.SizedBox(height: 20),

                      // Title
                      pw.Center(
                        child: pw.Text(
                          'KYU EXAM FORM\nFORM NO: 16387',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 14,
                            color: PdfColors.blue900,
                            fontWeight: pw.FontWeight.bold,
                            decoration: pw.TextDecoration.underline,
                          ),
                        ),
                      ),

                      pw.SizedBox(height: 12),

                      pw.Padding(
                          padding: const pw.EdgeInsets.all(10),
                          child:pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'Enroll No: ${student.enrollNo}',
                                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                              ),
                              pw.SizedBox(width: 280),
                              pw.Container(
                                width: 90,
                                height: 100,
                                decoration: pw.BoxDecoration(
                                  borderRadius: pw.BorderRadius.circular(10),
                                  border: pw.Border.all(color: PdfColors.grey),
                                ),
                                child: pw.Image(studentImage, fit: pw.BoxFit.cover),
                              ),
                            ],
                          )
                      ),


                      pw.SizedBox(height: 10),

                      // Student Details Box
                      pw.Container(
                        padding: const pw.EdgeInsets.all(15),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            bulletPdf('Student\'s Name:', '${student.name} ${student.fatherName} ${student.surname}'),
                            pw.SizedBox(height: 10),
                            bulletPdf('Address:', student.address),
                            pw.SizedBox(height: 10),
                            bulletPdf('Res./Mob. No.:', student.contactNo),
                            pw.SizedBox(height: 10),
                            bulletPdf('Branch Name:', student.branchName!),
                            pw.SizedBox(height: 10),
                            bulletPdf('Present Belt:', student.beltName!),
                            pw.SizedBox(height: 10),
                            bulletPdf('Test For:', '2nd Kyu Brown'),
                            pw.SizedBox(height: 10),
                            bulletPdf('Exam Fees:', student.beltFee!),
                            pw.SizedBox(height: 10),
                            bulletPdf('Exam Date:', '13/04/2025'),
                            pw.SizedBox(height: 10),
                            bulletPdf('Exam Start Time:', '05:00 PM'),
                            pw.SizedBox(height: 10),
                            bulletPdf('Exam End Time:', 'PM'),
                            pw.SizedBox(height: 10),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 10),

                      // Official Use Section
                      pw.Center(
                        child: pw.Text(
                          'For Official Use Only',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            decoration: pw.TextDecoration.underline,
                            color: PdfColors.red900,
                          ),
                        ),
                      ),


                      pw.SizedBox(height: 10),

                      pw.Container(
                        padding: const pw.EdgeInsets.all(8),
                        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black)),
                        child: pw.Row(
                          children: [
                            pw.Expanded(
                                child: pw.Text('New Rank:', style: const pw.TextStyle(fontSize: 9, color: PdfColors.black))),
                            pw.Expanded(
                                child:
                                pw.Text('Certificate No:', style: const pw.TextStyle(fontSize: 9, color: PdfColors.black))),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 20),

                      // Fee Warning
                      pw.Center(
                        child: pw.Text(
                          'Fees Must be Paid Before Examination & Monthly Fees Must Be Current.',
                          style: pw.TextStyle(
                            fontSize: 11,
                            color: PdfColors.red800,
                            decoration: pw.TextDecoration.underline,
                            fontWeight: pw.FontWeight.bold,
                          ),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),

                      pw.SizedBox(height: 20),

                      // Disclaimer
                      pw.Text(
                        'Important: I hereby release F.S.K.A. and its officials of any pain, injury/fracture which may occur while conducting the examinations. I have fully understood the format of examination and agree to abide by it.',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.normal,),
                      ),

                      pw.SizedBox(height: 40),

                      // Signatures
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(10),
                          child:pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              signatureBoxPdf('Signature of Applicant'),
                              signatureBoxPdf('Signature of Parents'),
                            ],
                          )
                      ),



                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final outputDir = await getTemporaryDirectory();
    final file = File('${outputDir.path}/Karate_Kyu_Exam_Form.pdf');
    await file.writeAsBytes(await pdf.save());

    hideLoader();
    await Share.shareXFiles([XFile(file.path)], text: 'Karate KYU Exam Form PDF');
  } catch (e) {
    hideLoader();
    print('PDF Generation Error: $e');
  }
}



/// *****************************************************************


Future<void> generateAndShareApplicationPdf(Student student) async {
  try {
    showLoader(title: "Generating PDF...", message: "Please wait while we prepare your application form...");

    final pdf = pw.Document();

    final Uint8List bgImageBytes = (await rootBundle.load('assets/img/img.png')).buffer.asUint8List();
    final Uint8List logoImageBytes = (await rootBundle.load('assets/img/logo.png')).buffer.asUint8List();

    final bgImage = pw.MemoryImage(bgImageBytes);
    final logoImage = pw.MemoryImage(logoImageBytes);

    final Uint8List studentImageBytes = (await NetworkAssetBundle(Uri.parse('${Api.imgUrl}${student.studentPhoto}')).load('')).buffer.asUint8List();
    final studentImage = pw.MemoryImage(studentImageBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(15),
        build: (pw.Context context) {
          return pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.black, width: 2),
              ),
              child:pw.Stack(
                children: [
                  pw.Positioned.fill(child: pw.Image(bgImage, fit: pw.BoxFit.cover)),

                  pw.Padding(
                    padding: const pw.EdgeInsets.all(20),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pdfHeader(logoImage),

                        pw.SizedBox(height: 10),
                        pw.Center(
                          child: pw.Text(
                            'APPLICATION FORM',
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              decoration: pw.TextDecoration.underline,
                              color: PdfColors.blue800,
                            ),
                          ),
                        ),

                        pw.SizedBox(height: 10),

                        pw.Text('To,', style: const pw.TextStyle(fontSize: 9)),
                        pw.Text('The Chief Instructor', style: const pw.TextStyle(fontSize: 9)),
                        pw.Text('Funakoshi Shotokan Karate-Do Association', style: const pw.TextStyle(fontSize: 9)),
                        pw.SizedBox(height: 6),

                        pw.Text('Enroll No: ${student.enrollNo}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 8),

                        pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Expanded(
                              child: pw.Text(
                                'I request in the favour of you, admitting my son/daughter/self ${student.name} ${student.fatherName} ${student.surname}. Relevant particulars are given below. I have read all the rules, regulations & conditions stated therein.',
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                            ),
                            pw.SizedBox(width: 30),
                            pw.Container(
                              width: 80,
                              height: 80,
                              decoration: pw.BoxDecoration(
                                borderRadius: pw.BorderRadius.circular(6),
                                border: pw.Border.all(color: PdfColors.black, width: 0.5),
                                image: pw.DecorationImage(
                                  image: studentImage,
                                  fit: pw.BoxFit.cover,
                                ),
                              ),
                            ),
                            pw.SizedBox(width: 30),
                          ],
                        ),

                        pw.SizedBox(height: 8),

                        bulletPdf("Student's Name:", '${student.name} ${student.fatherName} ${student.surname}'),
                        bulletPdf('Parent Address:', student.address),
                        bulletPdf('Mob No:', student.contactNo),
                        bulletPdf('Email:', student.email),

                        pw.SizedBox(height: 8),

                        infoRowPdf('Date of Birth:', student.dob, 'Age:', ' - Years'),
                        infoRowPdf('Gender:', student.gender, 'Marital Status:', '-'),
                        infoRowPdf('Height:', student.height, 'Weight:', student.weight),
                        infoRowPdf('Blood Group:', student.bloodGroup, 'Aadhaar No:', student.aadharNo),

                        pw.SizedBox(height: 8),

                        bulletPdf('Any Physical Disability:', student.disability),
                        bulletPdf('Operation History:', 'Yes/No'),
                        bulletPdf('Police Record:', '-'),
                        bulletPdf('Father\'s Name & Occupation:', '${student.fatherName} & ${student.occupation}'),
                        bulletPdf('Mother\'s Name:', student.motherName),
                        bulletPdf('Reference By:', student.referenceBy),
                        bulletPdf('Previous Martial Arts Experience:', student.experience),

                        pw.SizedBox(height: 8),

                        pw.Text(
                          'Recommendation: In my opinion, He/She is medically Fit / Unfit for Martial Arts.',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                        ),

                        pw.SizedBox(height: 40),

                        pw.Padding(
                            padding: const pw.EdgeInsets.all(20),
                            child:pw.Row(
                              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                              children: [
                                signatureBoxPdf('(Signature of Student)'),
                                signatureBoxPdf('(Signature of Parent/Guardian)'),
                              ],
                            )
                        ),

                        pw.SizedBox(height: 20),

                        officialUseSectionPdf(student),
                      ],
                    ),
                  ),
                ],
              )
          );
        },
      ),
    );

    final outputDir = await getTemporaryDirectory();
    final file = File('${outputDir.path}/Karate_Application_Form.pdf');
    await file.writeAsBytes(await pdf.save());

    hideLoader();

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Karate Application Form PDF',
    );

  } catch (e) {
    hideLoader();
    AppSnackbar.show(
      title: "Error",
      message: "Failed to generate PDF: $e",
      type: SnackbarType.error,
    );
  }
}

// ✅ Improved Header Widget
pw.Widget pdfHeader(pw.ImageProvider logoImage) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 8),
    decoration: const pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(color: PdfColors.grey600, width: 0.5),
      ),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 60,
          height: 60,
          child: pw.Image(logoImage, fit: pw.BoxFit.contain),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Funakoshi Shotokan Karate-Do Association',
                style: pw.TextStyle(
                  fontSize: 16,
                  color: PdfColors.red800,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Reg No: G.B.B.S.D. 1944/2014/F - 66216/MUMBAI/MAHARASHTRA',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Head Office: B-102, Kailash Bhavan CHS Ltd, Plot No-39, Sector-4, Kharghar, Navi Mumbai-410210',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Shihan Ganesh A. Margaje (President) | Sankashti Margaje (Technical Director)',
                style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

pw.Widget bulletPdf(String title, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.RichText(
      text: pw.TextSpan(
        style: const pw.TextStyle(color: PdfColors.black, fontSize: 9),
        children: [
          pw.TextSpan(text: '- ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TextSpan(text: '$title ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TextSpan(text: value),
        ],
      ),
    ),
  );
}

pw.Widget infoRowPdf(String leftTitle, String leftValue, String rightTitle, String rightValue) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.RichText(
            text: pw.TextSpan(
              style: const pw.TextStyle(color: PdfColors.black, fontSize: 9),
              children: [
                pw.TextSpan(text: '$leftTitle ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.TextSpan(text: leftValue),
              ],
            ),
          ),
        ),
        pw.Expanded(
          child: pw.RichText(
            text: pw.TextSpan(
              style: const pw.TextStyle(color: PdfColors.black, fontSize: 9),
              children: [
                pw.TextSpan(text: '$rightTitle ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.TextSpan(text: rightValue),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

pw.Widget signatureBoxPdf(String label) {
  return pw.Container(
    width: 140,
    padding: const pw.EdgeInsets.only(bottom: 6),
    decoration: const pw.BoxDecoration(
      border: pw.Border(
        top:  pw.BorderSide(color: PdfColors.black,),
        // bottom: pw.BorderSide(color: PdfColors.black,),
      ),
    ),
    child: pw.Center(
      child: pw.Text(
        label,
        style: pw.TextStyle(fontSize: 8,fontWeight: pw.FontWeight.bold),
      ),
    ),
  );
}

pw.Widget officialUseSectionPdf(Student student) {
  return pw.Container(
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.black),
      color: PdfColors.grey100,
      borderRadius: pw.BorderRadius.circular(6),
    ),
    padding: const pw.EdgeInsets.all(8),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Center(
          child: pw.Text(
            'Only For Official Use',
            style: pw.TextStyle(
              color: PdfColors.red,
              fontWeight: pw.FontWeight.bold,
              decoration: pw.TextDecoration.underline,
            ),
          ),
        ),
        pw.SizedBox(height: 6),

        infoRowPdf('Date of Joining:', student.admissionDate, 'Dojo Chief Instructor:', 'Sempei Vivek Suryawanshi'),
        infoRowPdf('Grading Record:', student.beltName.toString(), 'Sub-Branch:', student.branchName.toString()),

         ],
    ),
  );
}



/// ************************************************************************************ receipt generate

//
// Future<void> generatePdfReceipt(FeeReceipt receipt) async {
//   try {
//     showLoader(title: "Generating PDF...", message: "Please wait while we prepare your receipt...");
//
//     final pdf = pw.Document();
//     final student = receipt.student;
//
//     final logoBytes = (await rootBundle.load('assets/img/logo.png')).buffer.asUint8List();
//
//     // Student image (from network)
//     final studentImageUrl = "${Api.imgUrl}${student.image}";
//     final studentImageBytes = (await http.get(Uri.parse(studentImageUrl))).bodyBytes;
//     final studentImageProvider = pw.MemoryImage(studentImageBytes);
//
//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.all(30),
//         build: (pw.Context context) => [
//           pw.Container(
//             padding: const pw.EdgeInsets.all(16),
//             decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black)),
//             child: pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 // HEADER SECTION
//                 pw.Row(
//                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                   children: [
//                     pw.Container(
//                       width: 60,
//                       height: 60,
//                       child: pw.Image(pw.MemoryImage(logoBytes), fit: pw.BoxFit.contain),
//                     ),
//                     pw.SizedBox(width: 12),
//                     pw.Expanded(
//                       child: pw.Column(
//                         crossAxisAlignment: pw.CrossAxisAlignment.center,
//                         children: [
//                           pw.Text(
//                             'FUNAKOSHI SHOTOKAN KARATE-DO ASSOCIATION',
//                             style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16,color: PdfColors.grey900),
//                           ),
//
//                           pw.SizedBox(height: 2),
//
//                           pw.Text(
//                             'HEAD-OFFICE: B-102, Kailash Bhavan CHS Ltd, Plot No -39, Sector-4, Kharghar, Navi Mumbai.',
//                             style: pw.TextStyle(fontSize: 9,fontWeight: pw.FontWeight.normal,color: PdfColors.grey700),
//                           ),
//
//                           pw.SizedBox(height: 2),
//
//                           pw.Text('PRESIDENT - Shihan Ganesh A. Margaje',
//                               style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold,color: PdfColors.grey800)),
//
//                         ],
//                       ),
//                     ),
//
//                   ],
//                 ),
//
//
//                 pw.SizedBox(height: 5),
//
//                 pw.Divider(thickness: 0.8, color: PdfColors.grey800),
//
//
//                 pw.Container(
//                   padding: const pw.EdgeInsets.all(10),
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.grey),
//                   ),
//                   child: pw.Row(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                     children: [
//                       // Left: Student Info
//                       pw.Expanded(
//                         child: pw.Column(
//                           crossAxisAlignment: pw.CrossAxisAlignment.start,
//                           children: [
//                             _infoRow(
//                               'Receipt No: ${receipt.receiptId}',
//                               'Date: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(receipt.paymentDate))}',
//                             ),
//                             pw.SizedBox(height: 6),
//                             _infoRow(
//                               'Student Name: ${student.name} ${student.surname}',
//                               'Enroll No: ${student.enrollNo}',
//                             ),
//                             pw.SizedBox(height: 6),
//                             _infoRow(
//                               'Branch: ${student.branchName}',
//                               'Belt: ${student.beltName}',
//                             ),
//                             pw.SizedBox(height: 6),
//                             pw.Text(
//                               'Qualification: ${student.qualification}',
//                               style: const pw.TextStyle(fontSize: 10),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       pw.SizedBox(width: 15),
//
//                       // Right: Student Photo
//                       pw.Container(
//                         width: 60,
//                         height: 70,
//                         decoration: pw.BoxDecoration(
//                           border: pw.Border.all(color: PdfColors.grey800),
//                         ),
//                         child: pw.Image(studentImageProvider, fit: pw.BoxFit.cover),
//                       ),
//                     ],
//                   ),
//                 ),
//
//
//                 pw.SizedBox(height: 16),
//
//                 // FEE TABLE SECTION
//                 pw.Container(
//                   decoration: pw.BoxDecoration(
//                     border: pw.Border.all(color: PdfColors.black),
//                   ),
//                   child: pw.Table(
//                     border: pw.TableBorder.symmetric(
//                       inside: const pw.BorderSide(color: PdfColors.grey),
//                       outside: const pw.BorderSide(color: PdfColors.black),
//                     ),
//                     columnWidths: const {
//                       0: pw.FlexColumnWidth(2),
//                       1: pw.FlexColumnWidth(4),
//                       2: pw.FlexColumnWidth(2),
//                       3: pw.FlexColumnWidth(2),
//                       4: pw.FlexColumnWidth(2),
//                       5: pw.FlexColumnWidth(2),
//                       6: pw.FlexColumnWidth(2),
//                     },
//                     children: [
//                       pw.TableRow(
//                         decoration: const pw.BoxDecoration(color: PdfColors.grey300),
//                         children: _tableHeaders([
//                           'Fee Type',
//                           'Particular',
//                           'Amount',
//                           'Late Fee',
//                           'Pay Mode',
//                           'Bank Name',
//                           'Cheque No.',
//                         ]),
//                       ),
//                       pw.TableRow(
//                         children: _tableRowData([
//                           '${receipt.monthsPaid}-Month${receipt.monthsPaid > 1 ? 's' : ''}',
//                           getPaidMonths(receipt.startDate, receipt.monthsPaid),
//                           'Rs. ${receipt.originalFee}',
//                           'Rs. 0',
//                           receipt.paymentMode,
//                           '-',
//                           '-',
//                         ]),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 pw.SizedBox(height: 10),
//
//
//
//                 pw.Container(
//                   padding: const pw.EdgeInsets.all(10),
//                   decoration: pw.BoxDecoration(
//                     color: PdfColors.white,
//                     border: pw.Border.all(color: PdfColors.black, width: 1),
//                   ),
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text(
//                         'Payment Summary',
//                         style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline),
//                       ),
//                       pw.SizedBox(height: 10),
//
//                       pw.Row(
//                         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                         children: [
//                           _amountRow('Amount:', 'Rs. ${receipt.originalFee}'),
//                           _amountRow('Late Fee:', 'Rs. 0'),
//                         ],
//                       ),
//
//                       pw.SizedBox(height: 5),
//
//                       pw.Row(
//                         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                         children: [
//                           _amountRow('Discount:', 'Rs. ${receipt.discount}'),
//                           _amountRow('Balance:', 'Rs. 0'),
//                         ],
//                       ),
//
//                       pw.SizedBox(height: 5),
//
//                       pw.Divider(color: PdfColors.grey),
//
//                       pw.Row(
//                         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                         children: [
//                           _amountRow('Total Paid:', 'Rs. ${receipt.paidAmount}', bold: true),
//                           pw.SizedBox(height: 10),
//
//                           pw.Row(
//                               children: [
//                                 pw.Text(
//                                   'Total Paid (in words):',
//                                   style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
//                                 ),
//
//                                 pw.Text(
//                                   '${NumberToWord().convert('en-in', receipt.paidAmount.toInt()).toUpperCase()} RUPEES ONLY.',
//                                   style: const pw.TextStyle(fontSize: 10),
//                                 ),
//                               ]
//                           )
//                         ],
//                       ),
//
//
//                     ],
//                   ),
//                 ),
//
//
//
//                 pw.SizedBox(height: 10),
//
//                 pw.Text('* If the cheque gets bounced, a penalty of Rs.500 will be charged.', style: pw.TextStyle(fontSize: 10,fontWeight: pw.FontWeight.normal,color: PdfColors.grey800)),
//                 pw.Text('* All receipts are valid after successful transactions only.', style:  pw.TextStyle(fontSize: 10,fontWeight: pw.FontWeight.normal,color: PdfColors.grey800)),
//                 pw.Text('* Goods once sold cannot be taken back or exchanged.', style: pw.TextStyle(fontSize: 10,fontWeight: pw.FontWeight.normal,color: PdfColors.grey800)),
//
//                 pw.SizedBox(height: 10),
//
//                 pw.Align(
//                   alignment: pw.Alignment.centerRight,
//                   child: pw.Padding(child :pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.end,
//                     children: [
//                       pw.Text('Receiver Signature', style: pw.TextStyle(fontSize: 12,fontWeight: pw.FontWeight.bold,color: PdfColors.grey800) ),
//                       pw.SizedBox(height: 20),
//                       pw.Text('(DOJO CHIEF INSTRUCTOR)', style: pw.TextStyle(fontSize: 12,fontWeight: pw.FontWeight.bold,color: PdfColors.grey800)),
//                     ],
//                   ), padding: const pw.EdgeInsets.all(8),
//                 )
//                 ),
//
//
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//
//     final output = await getTemporaryDirectory();
//     final file = File("${output.path}/receipt_${receipt.receiptId}.pdf");
//     await file.writeAsBytes(await pdf.save());
//     hideLoader();
//
//     //await Share.shareXFiles([XFile(file.path)], text: 'Karate Fee Receipt');
//
//     // 2. Prepare custom message
//     final message = 'Hi ${student.name} ${student.surname},\nHere is your Karate fee receipt.';
//
//     // 3. Share file via native dialog
//     await Share.shareXFiles(
//       [XFile(file.path)],
//       text: message,
//       subject: 'Karate Fee Receipt',
//     );
//
//   } catch (e) {
//     hideLoader();
//     print('PDF Generation Error: $e');
//   }
// }


// Note: This is the updated PDF generation code with improved colors and fonts based on your design preview


Future<void> generatePdfReceipt(FeeReceipt receipt) async {
  try {
    showLoader(title: "Generating PDF...", message: "Please wait while we prepare your receipt...");

    final pdf = pw.Document();
    final student = receipt.student;

    final logoBytes = (await rootBundle.load('assets/img/logo.png')).buffer.asUint8List();
    final studentImageUrl = "${Api.imgUrl}${student.image}";
    final studentImageBytes = (await http.get(Uri.parse(studentImageUrl))).bodyBytes;
    final studentImageProvider = pw.MemoryImage(studentImageBytes);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        build: (pw.Context context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.blue900)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 60,
                      height: 60,
                      child: pw.Image(pw.MemoryImage(logoBytes), fit: pw.BoxFit.contain),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Text(
                            'FUNAKOSHI SHOTOKAN KARATE-DO ASSOCIATION',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.blue900),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'HEAD-OFFICE: B-102, Kailash Bhavan CHS Ltd, Plot No -39, Sector-4, Kharghar, Navi Mumbai.',
                            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'PRESIDENT - Shihan Ganesh A. Margaje',
                            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.red800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Divider(thickness: 0.8, color: PdfColors.blue900),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey600),
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            _infoRow('Receipt No: ${receipt.receiptId}', 'Date: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(receipt.paymentDate))}'),
                            pw.SizedBox(height: 6),
                            _infoRow('Student Name: ${student.name} ${student.surname}', 'Enroll No: ${student.enrollNo}'),
                            pw.SizedBox(height: 6),
                            _infoRow('Branch: ${student.branchName}', 'Belt: ${student.beltName}'),
                            pw.SizedBox(height: 6),
                            pw.Text('Qualification: ${student.qualification}', style: const pw.TextStyle(fontSize: 10)),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 15),
                      pw.Container(
                        width: 60,
                        height: 70,
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.green800),
                        ),
                        child: pw.Image(studentImageProvider, fit: pw.BoxFit.cover),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.black),
                  ),
                  child: pw.Table(
                    border: pw.TableBorder.symmetric(
                      inside: const pw.BorderSide(color: PdfColors.grey),
                      outside: const pw.BorderSide(color: PdfColors.black),
                    ),
                    columnWidths: const {
                      0: pw.FlexColumnWidth(2),
                      1: pw.FlexColumnWidth(4),
                      2: pw.FlexColumnWidth(2),
                      3: pw.FlexColumnWidth(2),
                      4: pw.FlexColumnWidth(2),
                      5: pw.FlexColumnWidth(2),
                      6: pw.FlexColumnWidth(2),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: PdfColors.blue100),
                        children: _tableHeaders(['Fee Type', 'Particular', 'Amount', 'Late Fee', 'Pay Mode', 'Bank Name', 'Cheque No.']),
                      ),
                      pw.TableRow(
                        children: _tableRowData([
                          '${receipt.monthsPaid}-Month${receipt.monthsPaid > 1 ? 's' : ''}',
                          getPaidMonths(receipt.startDate, receipt.monthsPaid),
                          'Rs. ${receipt.originalFee}',
                          'Rs. 0',
                          receipt.paymentMode,
                          '-',
                          '-',
                        ]),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    border: pw.Border.all(color: PdfColors.black, width: 1),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Payment Summary', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900, decoration: pw.TextDecoration.underline)),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          _amountRow('Amount:', 'Rs. ${receipt.originalFee}'),
                          _amountRow('Late Fee:', 'Rs. 0'),
                        ],
                      ),
                      pw.SizedBox(height: 5),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          _amountRow('Discount:', 'Rs. ${receipt.discount}'),
                          _amountRow('Balance:', 'Rs. 0'),
                        ],
                      ),
                      pw.SizedBox(height: 5),
                      pw.Divider(color: PdfColors.grey),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          _amountRow('Total Paid:', 'Rs. ${receipt.paidAmount}', bold: true),
                          pw.Row(children: [
                            pw.Text('Total Paid (in words): ', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                            pw.Text('${NumberToWord().convert('en-in', receipt.paidAmount.toInt()).toUpperCase()} RUPEES ONLY.', style: const pw.TextStyle(fontSize: 10)),
                          ]),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('* If the cheque gets bounced, a penalty of Rs.500 will be charged.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
                pw.Text('* All receipts are valid after successful transactions only.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
                pw.Text('* Goods once sold cannot be taken back or exchanged.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
                pw.SizedBox(height: 10),
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Receiver Signature', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                        pw.SizedBox(height: 20),
                        pw.Text('(DOJO CHIEF INSTRUCTOR)', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/receipt_${receipt.receiptId}.pdf");
    await file.writeAsBytes(await pdf.save());
    hideLoader();

    await Share.shareXFiles([
      XFile(file.path)
    ], text: 'Hi ${student.name} ${student.surname},\nHere is your Karate fee receipt.',
        subject: 'Karate Fee Receipt');

  } catch (e) {
    hideLoader();
    print('PDF Generation Error: \$e');
  }
}





List<pw.Widget> _tableHeaders(List<String> headers) {
  return headers.map((h) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(h, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
  )).toList();
}

List<pw.Widget> _tableRowData(List<String> data) {
  return data.map((d) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(d, style: const pw.TextStyle(fontSize: 9)),
  )).toList();
}

String getPaidMonths(String startDateStr, int monthsPaid) {
  DateTime startDate = DateTime.parse(startDateStr);
  List<String> monthNames = [];
  for (int i = 0; i < monthsPaid; i++) {
    DateTime month = DateTime(startDate.year, startDate.month + i);
    monthNames.add(DateFormat('MMMM yyyy').format(month));
  }
  return monthNames.join(', ');
}


pw.Widget _infoRow(String left, String right) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Expanded(
        child: pw.Text(left, style: const pw.TextStyle(fontSize: 10)),
      ),
      pw.SizedBox(width: 10),
      pw.Expanded(
        child: pw.Text(right, style: const pw.TextStyle(fontSize: 10)),
      ),
    ],
  );
}


pw.Widget _amountRow(String label, String value, {bool bold = false}) {
  return pw.Row(
    children: [
      pw.Text(
        label,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
      pw.SizedBox(width: 4),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    ],
  );
}
