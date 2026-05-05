import 'package:flutter/material.dart';
import 'mensagens/messagesFirestore.dart';

class MenuFirestore extends StatefulWidget {
  const MenuFirestore({super.key});

  @override
  State<MenuFirestore> createState() => _MenuFirestoreState();
}

class _MenuFirestoreState extends State<MenuFirestore> {
  final _user = TextEditingController();
  final _friend = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Escolha a opção"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => MessagesFirestore(
                    user: _user.text,
                    friend: _friend.text,
                  ),
                ));
              },
              child: const Text("Conversar", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 16),
            const Text("Seu usuário:"),
            TextField(controller: _user),
            const SizedBox(height: 16),
            const Text("Com quem você quer conversar?"),
            TextField(controller: _friend),
          ],
        ),
      ),
    );
  }
}