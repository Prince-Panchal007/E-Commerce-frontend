class ProductDTO{
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final List<String> images;
  final double ratings;
  final int discount;
  ProductDTO(this.id,this.name,this.description,this.price,this.category,this.images,this.ratings,this.discount);
}