class PopularWorkerEntity {
  final int id;
  final String name;
  final String role;
  final double ratting;
  final String distance;

  //final String image;
  PopularWorkerEntity({
    required this.distance,
    required this.id,
    //required this.image,
    required this.name,
    required this.ratting,
    required this.role,
  });
}
