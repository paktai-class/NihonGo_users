import 'package:flutter/material.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("contact_us")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const Text("Send us a message"),

            const SizedBox(height: 20),

            TextField(
              decoration: const InputDecoration(
                labelText: "message",
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("message_sent")),
                );
              },
              child: const Text("send"),
            ),

          ],
        ),
      ),
    );
  }
}