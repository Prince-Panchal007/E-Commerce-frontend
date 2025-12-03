import 'package:flutter/material.dart';

class Front extends StatefulWidget {
  const Front({super.key});

  @override
  State<Front> createState() => _FrontState();
}

class _FrontState extends State<Front> {
  final List<Map<String, dynamic>> categories = [
    {"id": 1, "name": "Electronics"},
    {"id": 2, "name": "Fashion"},
    {"id": 3, "name": "Home & Kitchen"},
    {"id": 4, "name": "Beauty"},
    {"id": 5, "name": "Sports"},
    {"id": 6, "name": "Toys"},
    {"id": 7, "name": "Books"},
    {"id": 8, "name": "Groceries"},
    {"id": 9, "name": "Health"},
    {"id": 10, "name": "Automotive"},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Shop by Category",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 120,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.6,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextButton(
                        onPressed: (){
                          print("Category ${category["name"]} CLicked!");
                        },
                        child: Text(
                          category['name'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      )
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              // GridView.builder(
              //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              //       crossAxisCount:
              //     ),
              //     itemBuilder: itemBuilder
              // )
            ],
          ),
        ),
      );
  }
}
