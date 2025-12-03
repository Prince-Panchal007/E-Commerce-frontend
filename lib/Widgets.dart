import 'package:flutter/material.dart';
import 'Product.dart';

Widget buildProductCard(BuildContext context,var na){

  return GestureDetector(
    onTap: (){
      Navigator.push(context, MaterialPageRoute(builder: (_)=>Product(obj: na)));
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 150,
          width: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: Colors.grey.shade200, // background for loading/error
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              "${na['images'][0]}",
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade300,
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.grey.shade600,
                    size: 40,
                  ),
                );
              },
            ),
          ),
        ),
        Container(
            padding: EdgeInsets.fromLTRB(8,3,0,0),
            alignment: Alignment.topLeft,
            width: 130,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(na["name"] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold)),

                buildStars(na["ratings"] as double),
                if(na["discount"]!=0)
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "₹${(na["price"] as double)-((na["price"] as double)*(na["discount"] as int)/100)} ",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        TextSpan(
                          text: "₹${na["price"]} ",
                          style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.lineThrough
                          ),
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "-${na["discount"]}%",
                              style: TextStyle(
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
                  Text("₹${na["price"]}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))
              ],
            )
        ),
      ],
    ),
  );
}

Widget buildSection(BuildContext context, var obj){
  return Row(
    spacing: 20,
    children: [
      for(var na in obj)
        buildProductCard(context, na),
    ],
  );
}

Widget buildStars(double rating) {
  List<Widget> stars = [];
  for (int i = 1; i <= 5; i++) {
    if (i <= rating) {
      stars.add(Icon(Icons.star, color: Colors.amber,size: 12));
    } else if (i - rating == 0.5) {
      stars.add(Icon(Icons.star_half, color: Colors.amber,size: 12));
    } else {
      stars.add(Icon(Icons.star_border, color: Colors.amber, size: 12));
    }
  }
  stars.add(Text(" $rating/5.0", style: TextStyle(fontSize: 12)));
  return Row(children: stars);
}