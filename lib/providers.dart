import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


final widthProvider = StateProvider<double>((ref) => 100);
final heightProvider = StateProvider<double>((ref) => 100);
final starsProvider = Provider.family<Widget, double>((ref, rating) {
  List<Widget> stars = [];
  for (int i = 1; i <= 5; i++) {
    if (i <= rating) {
      stars.add(const Icon(Icons.star, color: Colors.amber, size: 12));
    } else if (i - rating == 0.5) {
      stars.add(const Icon(Icons.star_half, color: Colors.amber, size: 12));
    } else {
      stars.add(const Icon(Icons.star_border, color: Colors.amber, size: 12));
    }
  }
  stars.add(Text(" $rating/5.0", style: const TextStyle(fontSize: 12)));
  return Row(children: stars);
});

final productsProvider =FutureProvider.family<List<dynamic>, String>((ref, url) async {
  final response = await http.get(Uri.parse(url));
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception("Failed to load data");
  }
});


final buildSectionProvider = Provider.family<Widget, List<dynamic>>((ref, obj) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 20,
      children: [
        for (var product in obj)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  image: DecorationImage(
                    image: NetworkImage("https://picsum.photos/200"),
                    // image: NetworkImage("${product["url"]}"),
                    fit: BoxFit.fill,
                  ),
                ),
                height: 150,
                width: 140,
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(8, 3, 0, 0),
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product["name"],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ref.watch(starsProvider(product["ratings"] as double)),
                    const SizedBox(height: 2),
                    if (product["discount"] != 0)
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                              "₹${(product["price"] as double) - ((product["price"] as double) * (product["discount"] as int) ~/ 100)} ",
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            TextSpan(
                              text: "₹${product["price"]} ",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  "-${product["discount"]}%",
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        "₹${product["price"]}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 17),
                      )
                  ],
                ),
              ),
            ],
          )
      ],
    ),
  );
});