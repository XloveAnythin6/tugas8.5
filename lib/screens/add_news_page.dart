import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddNewsPage extends StatefulWidget {
  const AddNewsPage({super.key});

  @override
  State<AddNewsPage> createState() => _AddNewsPageState();
}

class _AddNewsPageState extends State<AddNewsPage> {
  final titleC = TextEditingController();
  final contentC = TextEditingController();

  Future<void> addNews() async {
    await FirebaseFirestore.instance.collection("news").add({
      "title": titleC.text,
      "content": contentC.text,
      "imageUrl": "",
      "createdAt": Timestamp.now(),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Berita")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleC,
              decoration: const InputDecoration(labelText: "Judul"),
            ),
            TextField(
              controller: contentC,
              maxLines: 5,
              decoration: const InputDecoration(labelText: "Isi Berita"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: addNews,
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }
}
