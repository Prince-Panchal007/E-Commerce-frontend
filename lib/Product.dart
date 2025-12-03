import 'package:e_commerce/Widgets.dart';
import 'package:e_commerce/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'Home.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'ProductDTO.dart';

class Product extends ConsumerWidget {
  final obj;

  Product({super.key, required this.obj});

  final quantityProvider = StateProvider<int>((ref) => 1);
  final selectedSizeProvider = StateProvider<int>((ref) => 0);


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final product=obj;
    // final product = {
    //   "name": "T-shirt with Tape Details",
    //   "description":
    //   "This graphic t-shirt which is perfect for any occasion. Crafted from a soft and breathable fabric, it offers superior comfort and style.",
    //   "ratings": 4.5,
    //   "price": 999.0,
    //   "sizes": ["Small","Medium","Large","X-Large"],
    //   "url": "https://picsum.photos/300",
    //   "discount": 10,
    // };
    final reviews=[
      {
        "name": "Samantha D.",
        "date": "August 14, 2023",
        "review":
        "I absolutely love this t-shirt! The design is unique and the fabric feels so comfortable.",
      },
      {
        "name": "Alex M.",
        "date": "August 10, 2023",
        "review":
        "The colors are vibrant and the print quality is top-notch. Definitely gets a thumbs up!",
      }
    ];
    final newArrivals=[
      {
        "name":"T-shirt with Tape Details",
        "ratings":3.5,
        "price":999,
        "url":"https://picsum.photos/200",
        "discount":0
      },
      {
        "name":"Cargo Jeans",
        "ratings":4.0,
        "price":2499,
        "discount":10,
        "url":"https://picsum.photos/200"
      },
      {
        "name":"Oversized T-shirt",
        "ratings":3.0,
        "price":1199,
        "discount":5,
        "url":"https://picsum.photos/200"
      },
      {
        "name":"Graphic T-shirt",
        "ratings":5.0,
        "price":1099,
        "discount":15,
        "url":"https://picsum.photos/200"
      },
      {
        "name":" Stripped Shirt",
        "ratings":3.0,
        "price":1199,
        "discount":20,
        "url":"https://picsum.photos/200"
      }
    ];
    final products = ref.watch(productsProvider("http://10.0.2.2:8081/api/product/getNewArrivals"));


    return Scaffold(
      appBar: AppBar(
      title:Text("Shop.com",style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 25),),
    backgroundColor: Colors.black,
    elevation: 3,
      iconTheme: IconThemeData(color: Colors.white)),
      body: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        product["images"][0] as String,
                        width: width * 0.85,
                        height: width * 0.9,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(child: CircularProgressIndicator(),);
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: width * 0.85,
                            height: width * 0.9,
                            color: Colors.grey[300],
                            child: Icon(Icons.broken_image,size: 40,color: Colors.grey[700]),
                          );
                        },
                      )
                    ),
                  ),
                  Text(product["name"].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                  buildStars(product["ratings"] as double),
                  buildPrice(product),
                  Text(product["description"]! as String,
                    style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        height: 1.4),
                  ),
                  Divider(color: Colors.grey.shade300, height: 20),
                  const Text("Choose Size", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 5,
                      children: [
                        for(int i=0;i<product["sizes"].length;i++)
                        _sizeBox(ref,product["sizes"][i], i),
                      ],
                    ),
                  ),
                  Divider(color: Colors.grey.shade300, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Spacer(),
                      _quantitySelector(ref),
                      Spacer(),
                      _addToCartButton(ref),
                      Spacer()
                    ],
                  ),
                  Divider(color: Colors.grey.shade300, height: 20),
                  const TabBar(
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.black,
                    indicatorSize: TabBarIndicatorSize.label,
                    tabs: [
                      Tab(text: "Rating & Reviews")
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("All Reviews (451)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
                      TextButton.icon(
                        onPressed: () {
                          TextEditingController rev = TextEditingController();

                          showDialog(
                            context: context,
                            builder: (_) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text("Add Review",
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      TextField(
                                        controller: rev,
                                        maxLines: 4,
                                        style: TextStyle(color: Colors.white),
                                        decoration: InputDecoration(
                                          hintText: "Write your review…",
                                          hintStyle: TextStyle(color: Colors.white60),
                                          filled: true,
                                          fillColor: Colors.grey[900],
                                          contentPadding: const EdgeInsets.all(15),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: Text("Cancel", style: TextStyle(color: Colors.white60, fontSize: 16,),),
                                          ),
                                          const SizedBox(width: 5),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor: Colors.black,
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 22, vertical: 12),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                            ),
                                            onPressed: () =>Navigator.pop(context),
                                            child: Text("Submit", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16,),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        icon: Icon(Icons.add, color: Colors.black),
                        label: Text("Add Review",style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),),
                      )
                    ],
                  ),

                  for (var review in reviews)
                    _reviewCard(
                      name: review["name"]!,
                      date: review["date"]!,
                      review: review["review"]!,
                    ),

                  Divider(color: Colors.grey.shade300, height: 20),
                  Center(
                    child: Text("YOU MIGHT ALSO LIKE",style:
                      TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: products.when(
                      data: (products) => buildSection(context, products),
                      loading: () => const CircularProgressIndicator(),
                      error: (e, st) => Text("Error loading products"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget buildStars(double rating) {
    List<Widget> stars = [];
    for (int i = 1; i <= 5; i++) {
      if (i <= rating) {
        stars.add(const Icon(Icons.star, color: Colors.amber, size: 16));
      } else if (i - rating == 0.5) {
        stars.add(const Icon(Icons.star_half, color: Colors.amber, size: 16));
      } else {
        stars.add(const Icon(Icons.star_border, color: Colors.amber, size: 16));
      }
    }
    stars.add(Text("  $rating/5",style: const TextStyle(fontSize: 14, color: Colors.black87)));
    return Row(children: stars);
  }

  Widget buildPrice(product) {
    double original = product["price"];
    int discount = product["discount"];
    double discounted = original - ((original * discount) ~/ 100);
    return Row(
      children: [
        Text(
          "₹$discounted  ",
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black),
        ),

        if (discount > 0)
          Text(
            "₹$original",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.lineThrough,
            ),
          ),

        if (discount > 0)
          Container(
            margin: const EdgeInsets.only(left: 10),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text("-$discount%",
                style: const TextStyle(fontSize: 12, color: Colors.red)),
          ),
      ],
    );
  }

  Widget _sizeBox(WidgetRef ref, String text, int index) {
    final selected = ref.watch(selectedSizeProvider);

    return GestureDetector(
      onTap: () => ref.read(selectedSizeProvider.notifier).state = index,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected == index ? Colors.black : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Text(
          "   $text   ",
          style: TextStyle(
            color: selected == index ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
  Widget _quantitySelector(WidgetRef ref) {
    final qty = ref.watch(quantityProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (qty > 1) {
                ref.read(quantityProvider.notifier).state--;
              }
            },
            child: const Icon(Icons.remove, size: 22),
          ),
          Text("  $qty  ", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          GestureDetector(
            onTap: () {
              ref.read(quantityProvider.notifier).state++;
            },
            child: const Icon(Icons.add, size: 22),
          ),
        ],
      ),
    );
  }
  Widget _addToCartButton(WidgetRef ref) {
    final size = ref.watch(selectedSizeProvider);
    final qty = ref.watch(quantityProvider);

    return GestureDetector(
      onTap: () {
        debugPrint("Add to cart clicked!");
        debugPrint("Selected Size: $size");
        debugPrint("Quantity: $qty");
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(40),
        ),
        child: const Text("Add to Cart", style: TextStyle(color: Colors.white, fontSize: 16)),
      ),
    );
  }

  Widget _reviewCard({
    required String name,
    required String review,
    required String date,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children:
            List.generate(5, (index) => const Icon(Icons.star, size: 18, color: Colors.amber)),
          ),
          const SizedBox(height: 10),

          Text(name,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 5),
          Text(
            '"$review"',
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 10),
          Text("Posted on $date",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        ],
      ),
    );
  }
}
