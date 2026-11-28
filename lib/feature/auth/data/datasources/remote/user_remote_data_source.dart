
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

import '../../models/user/public_user_model.dart';
import '../../models/user/user_model.dart';

class UserRemoteDataSource {
  final FirebaseFirestore _fireStore;

  UserRemoteDataSource(this._fireStore);

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _fireStore.collection('users');

  CollectionReference<Map<String, dynamic>> get _publicUsersCollection =>
      _fireStore.collection('public_users');

  // Create private and public profiles together.
  Future<void> createUser(UserModel user) async {
    final batch = _fireStore.batch();

    final privateUserReference = _usersCollection.doc(user.uid);
    final publicUserReference = _publicUsersCollection.doc(user.uid);

    final publicUser = PublicUserModel(
      uid: user.uid,
      name: user.name,
      photoUrl: user.photoUrl,
    );

    batch.set(privateUserReference, {
      ...user.toJson(),
      'createdAt': Timestamp.fromDate(user.createdAt),
    });

    batch.set(publicUserReference, publicUser.toJson());

    await batch.commit();
  }

  // Get one private user profile.
  Future<UserModel?> getUser(String uid) async {
    final document = await _usersCollection.doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    final data = document.data()!;

    return UserModel(
      uid: data['uid'] as String,
      name: data['name'] as String,
      email: data['email'] as String,
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Update private and public profiles.
  Future<void> updateUser(UserModel user) async {
    final batch = _fireStore.batch();

    batch.update(_usersCollection.doc(user.uid), {
      'name': user.name,
      'email': user.email,
      'photoUrl': user.photoUrl,
    });

    final publicUser = PublicUserModel(
      uid: user.uid,
      name: user.name,
      photoUrl: user.photoUrl,
    );

    batch.set(
      _publicUsersCollection.doc(user.uid),
      publicUser.toJson(),
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  // Get all public users except the currently authenticated user.
  Future<List<PublicUserModel>> getAllUsers(String currentUserId) async {
    final snapshot = await _publicUsersCollection.get();

    debugPrint('PROJECT ID: ${_fireStore.app.options.projectId}');
    debugPrint('TOTAL PUBLIC USERS: ${snapshot.docs.length}');

    for (final document in snapshot.docs) {
      debugPrint('DOCUMENT ID: ${document.id}');
    }

    return snapshot.docs
        .where((document) => document.id != currentUserId)
        .map((document) => PublicUserModel.fromJson(document.data()))
        .toList();
  }


  // Save FCM token for the authenticated user's device.
  Future<void> saveFcmToken(String uid, String token) async {
    await _publicUsersCollection.doc(uid).set(
      {
        'fcmTokens': FieldValue.arrayUnion([token]),
      },
      SetOptions(merge: true),
    );
  }
}
