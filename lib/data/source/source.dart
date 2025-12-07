import 'dart:convert';

import '../model/song.dart';
import 'package:http/http.dart'
    as http; // nên dùng package:http thay vì sky_engine
import 'package:flutter/services.dart' show rootBundle;


abstract interface class DataSource {
  Future<List<Song>?> loadData();
}

class RemoteDataSource implements DataSource {
  @override
  Future<List<Song>?> loadData() async {
    const url = 'https://thantrieu.com/resources/braniumapis/songs.json';
    final uri = Uri.parse(url);
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final bodyContent = utf8.decode(response.bodyBytes);
      var songWapper = jsonDecode(bodyContent) as Map;
      var songs = songWapper['songs'] as List;
      List<Song> songList = songs.map((item) => Song.fromJson(item)).toList();
      return songList;
    } else {
      return null;
    }
  }
}

class LocalDataSource implements DataSource {
  @override
  Future<List<Song>?> loadData() async {

    final String reponse = await rootBundle.loadString('assets/songs.json');
    final jsonBody = jsonDecode(reponse) as Map;
    final songs = jsonBody['songs'] as List;
    List<Song> songList = songs.map((item) => Song.fromJson(item)).toList();
    return songList;

  }
}
