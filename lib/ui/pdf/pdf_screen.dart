import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdf_text/flutter_pdf_text.dart';
import '../../repository/gemini_api.dart';

class PdfRagPage extends StatefulWidget {
  @override
  _PdfRagPageState createState() => _PdfRagPageState();
}

class _PdfRagPageState extends State<PdfRagPage> {
  List<String> pdfTexts = [];
  final geminiApi = GeminiApi();
  final TextEditingController controller = TextEditingController();
  String reply = '';

  Future<void> pickAndReadPdfs() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      pdfTexts.clear();

      for (final file in result.files) {
        final filePath = file.path!;

        // Load the PDF using flutter_pdf_text
        final pdfDoc = await PDFDoc.fromPath(filePath);

        // Get the full text of the PDF
        final fullText = await pdfDoc.text;

        // Add to the list of texts
        pdfTexts.add(fullText);

        // (Optional) You can also access metadata:
        // final title = pdfDoc.info.title;
        // final author = pdfDoc.info.author;

        // Or page-level text:
        // final pageText = await pdfDoc.pages[0].text;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDFs loaded successfully!')),
      );
    }
  }

  Future<void> askQuestion(String question) async {
    final matches = pdfTexts.where(
          (text) => text.toLowerCase().contains(question.toLowerCase()),
    ).toList();

    if (matches.isEmpty) {
      setState(() {
        reply = 'No matching content found in the uploaded PDFs.';
      });
      return;
    }

    final fullContext = matches.join('\n\n');
    final safeContext = fullContext.substring(0, min(fullContext.length, 2000));

    final answer = await geminiApi.generateReplyWithContext(question, safeContext);

    setState(() {
      reply = answer;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PDF RAG with Gemini')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: pickAndReadPdfs,
              child: Text('Upload PDFs'),
            ),
            TextField(
              controller: controller,
              decoration: InputDecoration(labelText: 'Ask a question'),
            ),
            ElevatedButton(
              onPressed: () => askQuestion(controller.text),
              child: Text('Ask Gemini'),
            ),
            SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(reply),
              ),
            ),
          ],
        ),
      ),
    );
  }
}