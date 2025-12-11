import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditNewsPage extends StatefulWidget {
  final String newsId;

  const EditNewsPage({super.key, required this.newsId});

  @override
  State<EditNewsPage> createState() => _EditNewsPageState();
}

class _EditNewsPageState extends State<EditNewsPage> {
  final titleC = TextEditingController();
  final contentC = TextEditingController();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews() async {
    final doc = await FirebaseFirestore.instance
        .collection("news")
        .doc(widget.newsId)
        .get();

    titleC.text = doc["title"];
    contentC.text = doc["content"];

    setState(() => loading = false);
  }

  Future<void> updateNews() async {
    await FirebaseFirestore.instance
        .collection("news")
        .doc(widget.newsId)
        .update({
      "title": titleC.text,
      "content": contentC.text,
    });

    Navigator.pop(context);
  }

  Future<void> deleteNews() async {
    await FirebaseFirestore.instance
        .collection("news")
        .doc(widget.newsId)
        .delete();

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Berita")),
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
              onPressed: updateNews,
              child: const Text("Update"),
            ),

            const SizedBox(height: 10),

            TextButton(
              onPressed: deleteNews,
              child: const Text(
                "Hapus Berita",
                style: TextStyle(color: Colors.red),
              ),
            )
          ],
        ),
      ),
    );
  }
}
