
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// 1. TEAM MODEL
class TeamModel {
  final String id;
  final String name;
  final String badge;
  final String stadium;
  final String description;
  final String country;

  TeamModel({
    required this.id,
    required this.name,
    required this.badge,
    required this.stadium,
    required this.description,
    required this.country,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['idTeam'] ?? '',
      name: json['strTeam'] ?? 'Unknown',
      badge: json['strBadge'] ?? '',
      stadium: json['strStadium'] ?? 'Unknown',
      description: json['strDescriptionEN'] ?? 'No description',
      country: json['strCountry'] ?? 'Unknown',
    );
  }
}

// 2. PLAYER MODEL
class PlayerModel {
  final String name;
  final String photo;
  final String position;
  final String nationality;

  PlayerModel({
    required this.name,
    required this.photo,
    required this.position,
    required this.nationality,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    String cutout = json['strCutout'] ?? '';
    String thumb = json['strThumb'] ?? '';

    return PlayerModel(
      name: json['strPlayer'] ?? 'Unknown',
      photo: cutout.isNotEmpty ? cutout : thumb,
      position: json['strPosition'] ?? 'Unknown',
      nationality: json['strNationality'] ?? 'Unknown',
    );
  }
}

// 3. GET TEAMS API
Future<List<TeamModel>> getTeams() async {
  final response = await http.get(
    Uri.parse(
      'https://www.thesportsdb.com/api/v1/json/123/search_all_teams.php?l=English_Premier_League',
    ),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final List teams = data['teams'] ?? [];

    return teams
        .map((item) => TeamModel.fromJson(item))
        .toList();
  }

  throw Exception('Team API Error');
}

// 4. GET PLAYERS API
Future<List<PlayerModel>> getPlayers(String teamId) async {
  final response = await http.get(
    Uri.parse(
      'https://www.thesportsdb.com/api/v1/json/123/lookup_all_players.php?id=$teamId',
    ),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final List players = data['player'] ?? [];

    return players
        .map((item) => PlayerModel.fromJson(item))
        .toList();
  }

  throw Exception('Player API Error');
}

// 5. MAIN
void main() {
  runApp(const MyApp());
}

// 6. ROOT WIDGET
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Football App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// 7. HOME PAGE
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Premier League Teams',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<List<TeamModel>>(
        future: getTeams(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final teams = snapshot.data ?? [];

          return ListView.builder(
            itemCount: teams.length,
            itemBuilder: (context, index) {
              final team = teams[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: Image.network(
                    team.badge,
                    width: 50,
                    height: 50,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.sports_soccer);
                    },
                  ),

                  title: Text(
                    team.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(team.country),

                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DetailsPage(team: team);
                        },
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 8. TEAM DETAILS AND PLAYERS PAGE
class DetailsPage extends StatelessWidget {
  final TeamModel team;

  const DetailsPage({super.key, required this.team});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${team.name} Players'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,

        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text(team.name),
                    content: Text(
                      'Country: ${team.country}\n'
                      'Stadium: ${team.stadium}\n\n'
                      '${team.description}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Close'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),

      body: FutureBuilder<List<PlayerModel>>(
        future: getPlayers(team.id),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final players = snapshot.data ?? [];

          if (players.isEmpty) {
            return const Center(
              child: Text('No Players Found'),
            );
          }

          return ListView.builder(
            itemCount: players.length,

            itemBuilder: (context, index) {
              final player = players[index];

              return Card(
                margin: const EdgeInsets.all(10),

                child: ListTile(
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: player.photo.isNotEmpty
                        ? NetworkImage(player.photo)
                        : null,
                    child: player.photo.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),

                  title: Text(
                    player.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(player.position),

                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                  ),

                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text(player.name),

                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (player.photo.isNotEmpty)
                                Image.network(
                                  player.photo,
                                  height: 150,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.person,
                                      size: 100,
                                    );
                                  },
                                ),

                              const SizedBox(height: 15),

                              Text('Position: ${player.position}'),
                              Text('Country: ${player.nationality}'),
                            ],
                          ),

                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Close'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
