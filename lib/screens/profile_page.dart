import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser!;
  final nameC = TextEditingController();
  final bioC = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    // jika data user belum ada → buat default
    if (!doc.exists) {
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "name": "",
        "email": user.email,
        "bio": "",
      });
    }

    final data = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    nameC.text = data["name"] ?? "";
    bioC.text = data["bio"] ?? "";
  }

  Future<void> updateProfile() async {
    await FirebaseFirestore.instance.collection("users").doc(user.uid).update({
      "name": nameC.text,
      "bio": bioC.text,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profil diperbarui")),
    );
  }

  Future<void> deleteAccount() async {
    // hapus data firestore
    await FirebaseFirestore.instance.collection("users").doc(user.uid).delete();

    // hapus akun login
    await user.delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Akun dihapus")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil User")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Email: ${user.email}"),
            const SizedBox(height: 20),

            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: bioC,
              decoration: const InputDecoration(labelText: "Bio"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: updateProfile,
              child: const Text("Update Profil"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pop(context);
              },
              child: const Text("Logout"),
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: deleteAccount,
              child: const Text(
                "Hapus Akun",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
