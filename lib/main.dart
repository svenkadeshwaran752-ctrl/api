
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Future<List<dynamic>> getAnimals() async {
  final response = await http.get(
    Uri.parse(
      'https://api.inaturalist.org/v1/observations?taxon_id=1&per_page=100&photos=true',
    )
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['results'];
  }

  throw Exception('Failed to load animals');
}

void main() {
  runApp(const AnimalApp());
}

class AnimalApp extends StatelessWidget {
  const AnimalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AnimalHomePage(),
    );
  }
}

class AnimalHomePage extends StatelessWidget {
  const AnimalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F2),

      body: FutureBuilder<List<dynamic>>(
        future: getAnimals(),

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

          final animals = snapshot.data ?? [];

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: animals.length,

            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),

            itemBuilder: (context, index) {
              final item = animals[index];
              final taxon = item['taxon'];

              final animalName =
                  taxon?['preferred_common_name'] ??
                  taxon?['name'] ??
                  'Unknown Animal';

              final scientificName =
                  taxon?['name'] ?? 'Unknown';

              final imageUrl =
                  taxon?['default_photo']?['medium_url'];

              return Card(
                elevation: 4,
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,

                        child: imageUrl != null
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.pets,
                                    size: 60,
                                    color: Colors.green,
                                  );
                                },
                              )
                            : const Icon(
                                Icons.pets,
                                size: 60,
                                color: Colors.green,
                              ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(10),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            animalName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            scientificName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey, //grey
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
