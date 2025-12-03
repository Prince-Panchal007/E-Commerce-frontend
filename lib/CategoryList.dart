import 'package:e_commerce/Widgets.dart';
import 'package:e_commerce/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryList extends ConsumerWidget {
  final String category;
  CategoryList({super.key,required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final screenWidth = MediaQuery.of(context).size.width;
    final categoryProducts = ref.watch(productsProvider("http://10.0.2.2:8081/api/product/getProductsByCategory?category=$category"));
    return Scaffold(
      appBar: AppBar(
          title:Text("Shop.com",style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 25),),
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 3),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: categoryProducts.when(
            data: (products) => LayoutBuilder(
              builder: (context, constraints) {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.6,
                  ),
                  itemBuilder: (context, index) {
                    return buildProductCard(context, products[index]);
                  },
                );
              },
            ),
            loading: () => const CircularProgressIndicator(),
            error: (e, st) => Text("Error loading products"),
          ),
        ),
      ),
    );
  }
}
