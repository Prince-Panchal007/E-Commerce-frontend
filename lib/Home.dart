import "package:e_commerce/CategoryList.dart";
import "package:e_commerce/Product.dart";
import "package:e_commerce/providers.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import 'Widgets.dart';

class Home extends ConsumerWidget {
  Home({super.key});
  final categories=[
    {
      "name":"Casual",
      "url":"https://picsum.photos/200"
    },
    {
      "name":"Formal",
      "url":"https://picsum.photos/200"
    },
    {
      "name":"Party",
      "url":"https://picsum.photos/200"
    },
    {
      "name":"Gym",
      "url":"https://picsum.photos/200"
    },
    {
      "name":"Electronics",
      "url":"https://picsum.photos/200"
    },
  ];
  // final newArrivals=[
  //   {
  //     "name":"T-shirt with Tape Details",
  //     "ratings":3.5,
  //     "price":999.0,
  //     "url":"https://picsum.photos/200",
  //     "discount":0
  //   },
  //   {
  //     "name":"Cargo Jeans",
  //     "ratings":4.0,
  //     "price":2499.0,
  //     "discount":10,
  //     "url":"https://picsum.photos/200"
  //   },
  //   {
  //     "name":"Oversized T-shirt",
  //     "ratings":3.0,
  //     "price":1199.0,
  //     "discount":5,
  //     "url":"https://picsum.photos/200"
  //   },
  //   {
  //     "name":"Graphic T-shirt",
  //     "ratings":5.0,
  //     "price":1099.0,
  //     "discount":15,
  //     "url":"https://picsum.photos/200"
  //   },
  //   {
  //     "name":" Stripped Shirt",
  //     "ratings":3.0,
  //     "price":1199.0,
  //     "discount":20,
  //     "url":"https://picsum.photos/200"
  //   }
  // ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider("http://10.0.2.2:8081/api/product/getNewArrivals"));
    final categories = ref.watch(productsProvider("http://10.0.2.2:8081/api/category/getCategories"));

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      padding: EdgeInsets.fromLTRB(15,10,15,50),
      child: Column(
        spacing: 10,
        children: [
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              color: Color(0xffe9ecef),
            ),
            padding: EdgeInsets.fromLTRB(30, 20, 30, 20),
            child: categories.when(
              data: (categories) => buildCategory(context, categories),
              loading: () => const CircularProgressIndicator(),
              error: (e, st) => Text("Error loading Categories!"),
            ),
          ),
          Divider(
            height: 20,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: Colors.grey,
          ),
          Center(
            child: Text("NEW ARRIVALS",
              style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0,
                  decoration: TextDecoration.underline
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
          ElevatedButton(
              onPressed: (){
                Navigator.push(context, MaterialPageRoute(builder: (_)=>CategoryList(category: "All")));
              },
              style: ButtonStyle(elevation: WidgetStatePropertyAll(0), side: WidgetStatePropertyAll(BorderSide(color: Colors.black)),),
              child: Text("View All", style: TextStyle(color: Colors.black))
          ),
          Divider(
            height: 20,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: Colors.grey,
          )
        ],
      ),
    );
  }


  Widget buildCategory(BuildContext context, var categories){
    return Column(
      children: [
        Text("BROWSE BY \nCATEGORIES",
          style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
              decoration: TextDecoration.underline
          ),
        ),
        SizedBox(height: 15),
        for(var c in categories)
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_)=>CategoryList(category: c["name"])));
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0,0,0,15),
              child: Container(
                  alignment: Alignment.topLeft,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(c["image"]),
                        fit: BoxFit.fill,
                      ),
                      borderRadius: BorderRadius.circular(20)
                  ),
                  height: 150,
                  child: Text(c["name"]!,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  )
              ),
            ),
          ),
      ],
    );
  }
}