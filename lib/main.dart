import 'dart:convert';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:e_commerce/CategoryList.dart';
import 'package:e_commerce/Home.dart';
import 'package:e_commerce/Skeleton.dart';
import 'package:e_commerce/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Home.dart' as h;
import 'Product.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final newArrivals=[
    {
      "name":"T-shirt with Tape Details",
      "ratings":3.5,
      "price":999.0,
      "url":"https://picsum.photos/200",
      "discount":0
    },
    {
      "name":"Cargo Jeans",
      "ratings":4.0,
      "price":2499.0,
      "discount":10,
      "url":"https://picsum.photos/200"
    },
    {
      "name":"Oversized T-shirt",
      "ratings":3.0,
      "price":1199.0,
      "discount":5,
      "url":"https://picsum.photos/200"
    },
    {
      "name":"Graphic T-shirt",
      "ratings":5.0,
      "price":1099.0,
      "discount":15,
      "url":"https://picsum.photos/200"
    },
    {
      "name":" Stripped Shirt",
      "ratings":3.0,
      "price":1199.0,
      "discount":20,
      "url":"https://picsum.photos/200"
    }
  ];
    runApp(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(
                title:Text("Shop.com",style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 25),),
                backgroundColor: Colors.black,
                iconTheme: IconThemeData(color: Colors.white),
                elevation: 3),
            // body: CategoryList(category: "Mobiles"),
            body: Home(),
            // body: UserSkeleton(),
          ),
        ),
      ),
  );
}


