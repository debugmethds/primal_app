class Location4 {
  int? sembastId;    // local sembast id (record key)
  int? intId;        // server id
  int areaId;        // foreign key reference
  String location4Name;

  Location4({
    this.sembastId,
    this.intId,
    required this.areaId,
    required this.location4Name,
  });

  Map<String, dynamic> toMap() {
    return {
      'intId': intId,
      'area_id': areaId,
      'location4_name': location4Name,
    };
  }

  factory Location4.fromMap(Map<String, dynamic> map) {
    return Location4(
      intId: map['intId'],
      areaId: map['area_id'],
      location4Name: map['location4_name'],
    );
  }
}
