
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:karatemodal/Modal/studentModal.dart';
import '../Utility/Api.dart';
import '../Utility/PdfGanreterform.dart';

class StudentFormMobileScreen extends StatefulWidget {
  final Student studentData;

  const StudentFormMobileScreen({super.key, required this.studentData});

  @override
  State<StudentFormMobileScreen> createState() => _StudentFormMobileScreenState();
}

class _StudentFormMobileScreenState extends State<StudentFormMobileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var student = widget.studentData;
    // print("${Api.imgUrl}${student.studentPhoto}");
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Student Application Form",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () {
              generateAndShareKyuExamPdf(widget.studentData);
            },
            icon: const Icon(Icons.picture_as_pdf, size: 30),
          ),

          IconButton(
            onPressed: () {
              generateAndShareApplicationPdf(widget.studentData);
            },
            icon: const Icon(Icons.picture_as_pdf, size: 30),
          )
        ],
      ),

      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: NetworkImage('https://dextroonline.com/FSKADO/dextro/img/std_form.jpg'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.white70, BlendMode.lighten),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  headerSection(),
                  const SizedBox(height: 16),
                  centerTitle('APPLICATION FORM'),
                  const SizedBox(height: 16),
                  textParagraph('To\nThe Chief Instructor\nFunakoshi Shotokan Karate-Do Association'),

                  detailText('Enroll No:', student.enrollNo),

                  imageSection("${Api.imgUrl}${student.studentPhoto}"),

                  textParagraph('I request in the favour of you, admitting my son/daughter/self Aarush Atul More. Relevant particulars are given below. I have read all the rules, regulations & conditions stated therein.'),

                  sectionDivider('Personal Details'),
                  bullet('Student\'s Name:', '${student.name} ${student.surname}'),
                  bullet('Parent Address:', student.address),
                  bullet('Tel No:', '-'),
                  bullet('Mob No:', student.contactNo),
                  bullet('Email:', student.email),
                  const SizedBox(height: 8),
                  infoRow('Date of Birth:', '02-Sep-2014', 'Age:', '11 Years'),
                  infoRow('DOB:', student.dob, 'Gender:', student.gender),
                  infoRow('Height:', student.height, 'Weight:', student.weight),
                  infoRow('Blood Group:', student.bloodGroup, 'Aadhar:', student.aadharNo),
                  bullet('Any Physical Disability:', student.disability),
                  bullet('Operation History:', 'Yes/No'),
                  bullet('Police Record:', '-'),
                  bullet('Father\'s Name & Occupation:', '${student.fatherName} (${student.occupation})'),
                  bullet('Mother\'s Name:', student.motherName),
                  bullet('Experience:', student.experience),
                  bullet('Reference By:', student.referenceBy),
                  bullet('Previous Martial Arts Experience:', 'Yes'),
                  const SizedBox(height: 10),
                  recommendationSection(),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      signatureBox('(Signature of Student)'),
                      signatureBox('(Signature of Parent)'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  officialUseSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }



  Widget headerSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.network(
          'https://dextroonline.com/FSKADO/dextro/img/Logo_cer.png',
          width: 70,                // ✅ Increased logo size
          height: 70,               // ✅ Fixed height for better vertical balance
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,   // ✅ Center text block vertically
            children: [
              Text(
                'Funakoshi Shotokan Karate-Do Association',
                style: GoogleFonts.openSans(
                  textStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.red.shade800,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Reg No: G.B.B.S.D. 1944/2014/F - 66216/MUMBAI/MAHARASHTRA',
                style: TextStyle(fontSize: 11, color: Colors.black87, height: 1.2),
              ),
              const Text(
                'Head Office: B-102, Kailash Bhavan CHS, Plot 39, Sector-4, Kharghar, Navi Mumbai-410210',
                style: TextStyle(fontSize: 11, color: Colors.black87, height: 1.2),
              ),
              const Text(
                'Shihan Ganesh A. Margaje (President) | Sankashti Margaje (Technical Director)',
                style: TextStyle(fontSize: 11, color: Colors.black87, height: 1.2, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget centerTitle(String text) {
    return Center(
      child: Text(
        text,
        style: GoogleFonts.roboto(
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF003246),
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  Widget textParagraph(String text) {
    return Text(text, style: GoogleFonts.openSans(fontSize: 13, height: 1.5));
  }

  Widget detailText(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 13),
          children: [
            TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget bullet(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 13),
          children: [
            const TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String leftTitle, String leftValue, String rightTitle, String rightValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black, fontSize: 13),
                children: [
                  TextSpan(text: '$leftTitle ', style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: leftValue),
                ],
              ),
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black, fontSize: 13),
                children: [
                  TextSpan(text: '$rightTitle ', style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: rightValue),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionDivider(String title) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          title,
          style: GoogleFonts.openSans(fontSize: 14, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
        ),
      ),
    );
  }

  Widget imageSection(String url) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          width: 120,
          height: 130,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, size: 40, color: Colors.red),
        ),
      ),
    );
  }


  Widget recommendationSection() {
    return const Text.rich(
      TextSpan(
        text: 'Recommendation: ',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        children: [
          TextSpan(
            text: 'In my opinion, He/She is medically Fit / Unfit for Martial Arts.',
            style: TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Widget signatureBox(String label) {
    return Container(
      width: 140,
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black)),
      ),
      child: Center(
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget officialUseSection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Only For Official Use',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
            ),
          ),
          const SizedBox(height: 8),
          infoRow('Date of Joining:', widget.studentData.admissionDate, 'Dojo Chief Instructor:', 'Sempei Vivek Suryawanshi'),
          infoRow('Grading Record:', widget.studentData.beltName.toString(), 'Sub-Branch:', widget.studentData.branchName.toString()),
        ],
      ),
    );
  }
}
