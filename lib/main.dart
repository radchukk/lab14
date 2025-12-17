import 'dart:io'; // Для роботи з файлом фото
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Для MethodChannel
import 'package:image_picker/image_picker.dart'; // Для камери

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 14 Native',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const NativeFunctionScreen(),
    );
  }
}

class NativeFunctionScreen extends StatefulWidget {
  const NativeFunctionScreen({super.key});

  @override
  State<NativeFunctionScreen> createState() => _NativeFunctionScreenState();
}

class _NativeFunctionScreenState extends State<NativeFunctionScreen> {
  // 1. Налаштування каналу зв'язку (ім'я має бути як у MainActivity.kt)
  static const platform = MethodChannel('com.example.lab14/time');

  String _time = "Unknown time";
  File? _image; // Змінна для фото
  final ImagePicker _picker = ImagePicker();

  // --- ФУНКЦІЯ 1: Виклик нативного коду ---
  Future<void> _getNativeTime() async {
    String timeResult;
    try {
      // Викликаємо метод "getCurrentTime" у Android
      final String result = await platform.invokeMethod('getCurrentTime');
      timeResult = result;
    } on PlatformException catch (e) {
      timeResult = "Failed to get time: '${e.message}'.";
    }

    setState(() {
      _time = timeResult;
    });
  }

  // --- ФУНКЦІЯ 2: Камера ---
  Future<void> _takePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() {
        _image = File(photo.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Native Features"),
        backgroundColor: Colors.teal[100],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- БЛОК 1: НАТИВНИЙ ЧАС ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.teal[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.teal),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Native Android Time (Kotlin)",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _time,
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _getNativeTime,
                      icon: const Icon(Icons.access_time),
                      label: const Text("Get Time from OS"),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 10),

              // --- БЛОК 2: КАМЕРА ---
              const Text(
                "Camera Feature",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),

              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey),
                ),
                child: _image == null
                    ? const Center(child: Text("No image taken", style: TextStyle(color: Colors.grey)))
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(_image!, fit: BoxFit.cover),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Take Photo"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}