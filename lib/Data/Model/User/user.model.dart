import 'dart:convert';

class UserModel {
  String id;
  String name;
  String userName;
  String email;
  String age;
  String location;
  List<String>? friends;
  String? imgUrl;

  UserModel({
    required this.id,
    required this.userName,
    required this.email,
    required this.name,
    required this.age,
    required this.location,
    this.friends,
    this.imgUrl,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      "userName": userName,
      'email': email,
      "age": age,
      "location": location,
      'friends': friends,
      "imgUrl": imgUrl,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      name: map['name'],
      userName: map["userName"],
      email: map['email'],
      age: map['age'],
      location: map['location'],
      friends: List<String>.from(map['friends'] ?? []),
      imgUrl: map["imgUrl"],
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
