import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:semana14/database/database.dart';
import 'package:drift/drift.dart' as dr;
import '../api/Post.dart';
import '../api/Service.dart';
import 'ListaPost.dart';


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

  final TextEditingController txtId=TextEditingController();
  late Future<Post> _futurePost;

  @override
  void initState(){
    super.initState();
    _futurePost=Service.usuPost();
  }

  @override
  Widget build(BuildContext context) {

    final databaBase = AppDatabase(NativeDatabase.memory());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: Text('Consulta HTTP'),
        actions: [
          IconButton(
            icon: Icon(Icons.list),
            tooltip: 'Ver lista de posts',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ListaPost()),
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Container(
          child: FutureBuilder(
              future: _futurePost,
              builder: (context,snapshot){
                if(snapshot.hasData){
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      TextFormField(
                        controller: txtId,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          hintText: 'Ingrese ID'
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),

                    Row(
                      children: [
                        Expanded(child: ElevatedButton(
                            onPressed: (){
                              if(txtId.text.trim().isEmpty){
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Por favor ingrese un ID'),
                                    backgroundColor: Colors.orange,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }else{
                                setState(() {
                                  _futurePost=Service.ConsultaId(txtId.text);
                                });
                              }
                            },
                            child: Text('Consultar Post por ID')
                        ),
                        )
                      ],
                    ),
                      Text("ID: "+snapshot.data!.id.toString()),
                      Text("USERID: "+snapshot.data!.userId.toString()),
                      Text("TITLE: "+snapshot.data!.title.toString()),
                      Text("BODY: "+snapshot.data!.body.toString()),

                      SizedBox(
                        height: 20,
                      ),

                      Row(
                        children: [
                          Expanded(child: ElevatedButton(
                              onPressed: (){

                                databaBase.insertPost(PosteoCompanion(
                                  id: dr.Value(snapshot.data!.id),
                                  userId: dr.Value(snapshot.data!.userId),
                                  title: dr.Value(snapshot.data!.title),
                                  body: dr.Value(snapshot.data!.body),
                                )).then(
                                    (value) {
                                      Navigator.push(context,
                                      MaterialPageRoute(builder: (context)=>ListaPost()));
                                    }
                                );

                                //setState(() {
                                //});
                              },
                              child: Text('Guardar Post en SQlite')
                          ),
                          )
                        ],
                      ),

                    ],
                  );
                }else if(snapshot.hasError){
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 60,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Error al cargar los datos',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        SizedBox(height: 30),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              txtId.clear();
                              _futurePost = Service.usuPost();
                            });
                          },
                          icon: Icon(Icons.refresh),
                          label: Text('Reintentar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          ),
                        ),
                      ],
                    ),
                  );
                }else{
                  return Center(child: CircularProgressIndicator());
                }
              }),
        ),
      ),
    );
  }
}
