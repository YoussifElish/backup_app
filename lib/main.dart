import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BackupScreen(),
    );
  }
}

class BackupScreen extends StatefulWidget {
  const BackupScreen({Key? key}) : super(key: key);

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  File? selectedImage;
  String statusMessage = "لم يتم اختيار صورة";

  // دالة لاختيار صورة من استوديو الموبايل
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
        statusMessage = "تم اختيار الصورة، جاهز للرفع!";
      });
    }
  }

  // الدالة بتاعتك لرفع الصورة (مع تعديلات بسيطة لعرض النتيجة على الشاشة)
  Future<void> uploadImageViaHttp() async {
    if (selectedImage == null) return;

    setState(() {
      statusMessage = "جاري الرفع للكمبيوتر...";
    });

    // ⚠️ استبدل هذا الـ IP بالـ IP الخاص بجهاز الكمبيوتر بتاعك
    String pcIp = '192.168.1.5';
    String port = '5000';
    String uploadUrl = 'http://$pcIp:$port/upload';

    try {
      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.files.add(
        await http.MultipartFile.fromPath('image', selectedImage!.path),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        setState(() {
          statusMessage = "تم الرفع بنجاح! الصورة دلوقتي على جهازك.";
        });
      } else {
        setState(() {
          statusMessage = "فشل الرفع. كود الخطأ: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        statusMessage = "حدث خطأ: تأكد من تشغيل سكريبت الكمبيوتر والـ IP";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق الباك أب الخاص بي')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              statusMessage,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: pickImage,
              child: const Text('1. اختر صورة من الموبايل'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: selectedImage == null ? null : uploadImageViaHttp,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('2. ارفع الصورة للكمبيوتر'),
            ),
          ],
        ),
      ),
    );
  }
}
