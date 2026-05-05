import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../firebase_options.dart';
import 'models/mensagens.dart';

class MessagesFirestore extends StatefulWidget {
  final String user;
  final String friend;

  const MessagesFirestore({super.key, required this.user, required this.friend});

  @override
  State<MessagesFirestore> createState() => _MessagesFirestoreState();
}

class _MessagesFirestoreState extends State<MessagesFirestore> {
  final _msg = TextEditingController();
  final _user = TextEditingController();
  final _friend = TextEditingController();
  List _resultsList = [];
  late QuerySnapshot result;

  Future<void> inicializarFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    Firebase.initializeApp().whenComplete(() => print("Conectado"));
  }

  void _clicksend(BuildContext ctx) {
    Mensagens ms = Mensagens();
    ms.friend = _friend.text.toString().trim();
    ms.user = _user.text.toString().trim();
    ms.msg = _msg.text.toString().trim();
    ms.dt = DateTime.now();

    CollectionReference instanciaColecaoFirestore =
        FirebaseFirestore.instance.collection("msg");

    Future<void> addMsg() {
      return instanciaColecaoFirestore
          .doc(ms.dt.toString().trim())
          .set(ms.toJson())
          .then((value) => print("Mensagem adicionada"))
          .catchError((onError) => print("Erro ao gravar no banco $onError"));
    }

    addMsg();
  }

  Future<void> _buscaRegistro() async {
    var banco = FirebaseFirestore.instance.collection("msg");
    var filtronaColecao = banco;
    var consulta;

    consulta = await filtronaColecao
        .where("friend", isEqualTo: _friend.text.trim())
        .where("user", isEqualTo: _user.text.trim())
        .limit(100);

    result = await consulta.get();
    setState(() {
      _resultsList = result.docs;
    });
  }

  Widget _containerOldMessages() {
    return Container(
      color: Colors.transparent,
      height: 270,
      width: double.maxFinite,
      margin: const EdgeInsets.only(left: 3, right: 3, bottom: 0, top: 0),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _resultsList.isEmpty ? 0 : _resultsList.length,
        itemBuilder: (BuildContext ctx, int index) =>
            _buildMessageCard(ctx, _resultsList[index], widget.friend),
      ),
    );
  }

  Widget _buildMessageCard(BuildContext context, DocumentSnapshot document, String friend) {
    final mensagem = Mensagens.fromSnapshot(document);
    return Container(
      child: Card(
        child: InkWell(
          child: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1.0, bottom: 1.0),
                  child: Wrap(
                    runAlignment: WrapAlignment.start,
                    alignment: WrapAlignment.spaceAround,
                    children: [Text(mensagem.msg)],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 1.0, bottom: 1.0),
                  child: Wrap(
                    runAlignment: WrapAlignment.start,
                    alignment: WrapAlignment.spaceAround,
                    children: [Text(mensagem.dt.toString())],
                  ),
                ),
              ],
            ),
          ),
          onDoubleTap: () {
            print("Double tap");
          },
        ),
      ),
    );
  }

  Widget _body() {
    return ListView(
      padding: const EdgeInsets.all(9),
      children: [
        Text("Conversas com seu amigo: ${_friend.text}",
            style: const TextStyle(color: Colors.redAccent)),
        const Text(" ", style: TextStyle(fontSize: 12)),
        _containerOldMessages(),
        const Text("Digite a mensagem:",
            style: TextStyle(color: Colors.redAccent)),
        TextField(controller: _msg),
        const SizedBox(height: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => _clicksend(context),
          child: const Text("Enviar", style: TextStyle(color: Colors.white)),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: _buscaRegistro,
          child: const Text("Receber", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    inicializarFirebase();
    _user.text = widget.user.toString();
    _friend.text = widget.friend.toString();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mensagens"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _body(),
    );
  }
}