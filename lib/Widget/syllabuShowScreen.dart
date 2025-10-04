
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../Controller/BeltController.dart';
import '../Utility/AppSnackbar.dart';
import '../Utility/LoaderUtils.dart';

class SyllabusShowScreen extends StatefulWidget {
  final int beltId;
  final Color colorId;

  const SyllabusShowScreen({
    super.key,
    required this.beltId,
    required this.colorId,
  });

  @override
  State<SyllabusShowScreen> createState() => _SyllabusShowScreenState();
}

class _SyllabusShowScreenState extends State<SyllabusShowScreen> {
  final BeltController controller = Get.put(BeltController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSyllabus(widget.beltId);
    });
  }

  PdfColor flutterColorToPdfColor(Color color) {
    return PdfColor.fromInt(color.value);
  }

  PdfColor getPdfTextColor(Color backgroundColor) {
    return backgroundColor.computeLuminance() > 0.5 ? PdfColors.black : PdfColors.white;
  }

  Future<void> generateAndSharePdf() async {
    final syllabusData = controller.syllabus.value;
    if (syllabusData == null) return;

    try {
      // ✅ Show Loader Dialog
      showLoader(title: "Generating PDF...", message: "Please wait while we prepare your syllabus PDF.");

      final pdf = pw.Document();

      // ✅ Load logo from assets
      ByteData bytes = await rootBundle.load('assets/img/logo.png');
      Uint8List logoBytes = bytes.buffer.asUint8List();
      final imageLogo = pw.MemoryImage(logoBytes);

      final PdfColor headerColor = flutterColorToPdfColor(widget.colorId);

      pdf.addPage(
        pw.MultiPage(
          margin: const pw.EdgeInsets.all(20),
          build: (context) => [
            // ✅ Logo + Centered Title + President
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 50,
                  height: 50,
                  child: pw.Image(imageLogo, fit: pw.BoxFit.contain),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        "FUNAKOSHI SHOTOKAN KARATE - DO ASSOCIATION (FSKA)",
                        textAlign: pw.TextAlign.center,
                        maxLines: 2,
                        style: pw.TextStyle(
                          color: PdfColors.red,
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        "Shihan Ganesh A. Margaje ( President FSKA-DO )",
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 10.5,
                          color: PdfColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 6),
            pw.Divider(thickness: 1, color: PdfColors.black),
            pw.SizedBox(height: 8),

            // ✅ Dynamic Header Color Box
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              color: headerColor,
              child: pw.Center(
                child: pw.Text(
                  "${syllabusData.belt_level}TH ${syllabusData.beltName} Syllabus",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                    //color: PdfColors.black,
                    color: getPdfTextColor(widget.colorId),
                  ),
                ),
              ),
            ),
            pw.SizedBox(height: 10),

            // ✅ Full Table with All Side Borders
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black, width: 1),
              columnWidths: {
                0: const pw.FixedColumnWidth(30),
                1: const pw.FlexColumnWidth(),
                2: const pw.FixedColumnWidth(50),
              },
              children: [
                // Table Header Row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('No', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Exam Syllabus', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Marks', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                  ],
                ),
                // Syllabus Rows
                ...List.generate(syllabusData.syllabus.length, (index) {
                  final topic = syllabusData.syllabus[index];
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('${index + 1}', textAlign: pw.TextAlign.center),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(topic.topicName),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(''),
                      ),
                    ],
                  );
                }),
                // Extra Rows: Physical & Oral
                pw.TableRow(
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("")),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("Physical Fitness")),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("")),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("")),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("Oral - Above Basic In Japanese")),
                    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text("")),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      // ✅ Save PDF and Share
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/${syllabusData.beltName}_Syllabus.pdf');
      await file.writeAsBytes(await pdf.save());
      // ✅ Hide loader before sharing
      hideLoader();
      await Share.shareXFiles([XFile(file.path)], text: '${syllabusData.beltName} Syllabus PDF');
    } catch (e) {
      // ✅ Hide loader before sharing
      hideLoader();
      AppSnackbar.show(
        title: "Error",
        message: "Failed to generate PDF: $e",
        type: SnackbarType.error,
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: const Text("Belt Syllabus Screen",
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white,fontSize: 19)),
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: const Icon(Icons.picture_as_pdf,size: 30,),
              onPressed: generateAndSharePdf,
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.isNotEmpty) {
          return Center(child: Text(controller.errorMessage.value));
        }
        final syllabusData = controller.syllabus.value;
        if (syllabusData == null) {
          return Center(
            child: Text(
              "No Data Found",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800], fontSize: 16),
            ),
          );
        }
        final textColor = widget.colorId.computeLuminance() > 0.5 ? Colors.black : Colors.white;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/img/logo.png',
                    width: 50,
                    height: 50,
                  ),

                  const SizedBox(width: 10),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "FUNAKOSHI SHOTOKAN KARATE - DO ASSOCIATION (FSKA)",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: 4),

                        Text(
                          "Shihan Ganesh A. Margaje ( President FSKA-DO )",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),


              const SizedBox(height: 3),


              const Divider(thickness: 1, color: Colors.black),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                color: widget.colorId,
                child: Center(
                  child: Text(
                    "${syllabusData.belt_level}TH ${syllabusData.beltName} Syllabus",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Table(
                border: TableBorder.all(color: Colors.black),
                columnWidths: const {
                  0: FixedColumnWidth(30),
                  1: FlexColumnWidth(),
                  2: FixedColumnWidth(50),
                },
                children: [
                  const TableRow(
                    decoration: BoxDecoration(color: Colors.grey),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(6),
                        child: Text(
                          "No",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(6),
                        child: Text(
                          "Exam Syllabus",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(6),
                        child: Text(
                          "Marks",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  ...List.generate(syllabusData.syllabus.length, (index) {
                    final topic = syllabusData.syllabus[index];
                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            "${index + 1}",
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(topic.topicName),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(6),
                          child: Text(""),
                        ),
                      ],
                    );
                  }),
                  const TableRow(
                    children: [
                      Padding(padding: EdgeInsets.all(6), child: Text("")),
                      Padding(padding: EdgeInsets.all(6), child: Text("Physical Fitness")),
                      Padding(padding: EdgeInsets.all(6), child: Text("")),
                    ],
                  ),
                  const TableRow(
                    children: [
                      Padding(padding: EdgeInsets.all(6), child: Text("")),
                      Padding(padding: EdgeInsets.all(6), child: Text("Oral - Above Basic In Japanese")),
                      Padding(padding: EdgeInsets.all(6), child: Text("")),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}
