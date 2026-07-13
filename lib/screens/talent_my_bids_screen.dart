import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TalentMyBidsScreen extends StatelessWidget {
  const TalentMyBidsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text("Not logged in"));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Bids"),
        backgroundColor: const Color(0xFF265DF5),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("bids")
            .where("talentId", isEqualTo: user.uid)
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No bids yet"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final bid = docs[index].data();

              return ListTile(
                title: Text("₹ ${bid["amount"]}"),
                subtitle: Text(bid["message"] ?? ""),
                trailing: Text(bid["status"] ?? "pending"),
              );
            },
          );
        },
      ),
    );
  }
}