import 'dart:convert';
import 'package:http/http.dart' as http;
import 'Post.dart';

class Service{

  static Future<Post> usuPost() async{
    final response=await http.get(Uri.parse("https://jsonplaceholder.typicode.com/posts/1"),
    headers: {'Acccept':'application/json'});

    if(response.statusCode==200){
      return Post.fromJson(json.decode(response.body));
    }else{
      throw Exception('Error de Api');
    }
  }

  static Future<Post> ConsultaId(String id) async{
    final response=await http.get(Uri.parse("https://jsonplaceholder.typicode.com/posts/${id}"),
        headers: {'Acccept':'application/json'});

    if(response.statusCode==200){
      return Post.fromJson(json.decode(response.body));
    }else{
      throw Exception('Error de Api');
    }
  }


}
