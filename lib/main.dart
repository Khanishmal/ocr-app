import 'dart:html' as html;
import 'dart:js' as js;
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OCR Hierarchy Viewer',
      home: OCRScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class OCRScreen extends StatefulWidget {
  @override
  _OCRScreenState createState() => _OCRScreenState();
}

class _OCRScreenState extends State<OCRScreen> {
  String extractedText = '';
  Map<String, Map<String, List<String>>> data = {}; // building → apartment → members

  void uploadAndExtractText() {
    final uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final file = uploadInput.files!.first;
      final reader = html.FileReader();

      reader.readAsDataUrl(file);
      reader.onLoadEnd.listen((e) {
        final base64Image = reader.result as String;

        js.context.callMethod('extractTextFromImage', [
          base64Image,
          js.allowInterop((text) {
            setState(() {
              extractedText = text;
              data = parseTextHierarchy(text);
            });
          }),
        ]);
      });
    });
  }

  Map<String, Map<String, List<String>>> parseTextHierarchy(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    Map<String, Map<String, List<String>>> result = {};
    String? currentBuilding;
    String? currentApartment;

    for (final line in lines) {
      if (line.toLowerCase().startsWith('building')) {
        currentBuilding = line;
        result[currentBuilding] = {};
        currentApartment = null;
      } else if (line.toLowerCase().startsWith('apartment')) {
        currentApartment = line;
        if (currentBuilding != null) {
          result[currentBuilding]![currentApartment] = [];
        }
      } else {
        if (currentBuilding != null && currentApartment != null) {
          result[currentBuilding]![currentApartment]!.add(line);
        }
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('OCR Hierarchy Viewer')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: uploadAndExtractText,
              child: Text('Upload Image and Extract'),
            ),
            SizedBox(height: 20),
            if (data.isNotEmpty)
              ...data.entries.map((buildingEntry) {
                return ExpansionTile(
                  title: Text(buildingEntry.key, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  children: buildingEntry.value.entries.map((apartmentEntry) {
                    return ExpansionTile(
                      title: Text(apartmentEntry.key, style: TextStyle(fontSize: 16, color: Colors.blue)),
                      children: apartmentEntry.value.map((member) {
                        return ListTile(
                          title: ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Selected: $member')),
                              );
                            },
                            child: Text(member),
                          ),
                        );
                      }).toList(),
                    );
                  }).toList(),
                );
              }),
            if (extractedText.isNotEmpty && data.isEmpty)
              Text("No recognizable hierarchy found in text."),
          ],
        ),
      ),
    );
  }
}
