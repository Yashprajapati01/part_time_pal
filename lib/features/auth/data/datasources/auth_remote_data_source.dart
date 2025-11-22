import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password);
  Future<void> signOut();
  Stream<UserModel?> listenAuthState();
  Future<void> createUserDocument(UserModel user);
  Future<void> sendPasswordResetEmail(String email);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl(this.firebaseAuth, this.firestore);

  @override
  Future<UserModel> signIn(String email, String password) async {
    try {
      final userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw ServerException('Sign in failed: user is null');
      }

      return UserModel(
        id: user.uid,
        email: user.email ?? email,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Sign in failed', code: e.code);
    } catch (e) {
      throw ServerException('Unexpected error during sign in: $e');
    }
  }

  @override
  Future<UserModel> signUp(String email, String password) async {
    try {
      final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw ServerException('Sign up failed: user is null');
      }

      final userModel = UserModel(
        id: user.uid,
        email: user.email ?? email,
        createdAt: DateTime.now(),
      );

      await createUserDocument(userModel);

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Sign up failed', code: e.code);
    } catch (e) {
      throw ServerException('Unexpected error during sign up: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Sign out failed', code: e.code);
    } catch (e) {
      throw ServerException('Unexpected error during sign out: $e');
    }
  }

  @override
  Stream<UserModel?> listenAuthState() {
    return firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;

      return UserModel(
        id: user.uid,
        email: user.email ?? '',
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );
    });
  }

  @override
  Future<void> createUserDocument(UserModel user) async {
    try {
      await firestore.collection('users').doc(user.id).set(user.toFirestore());
    } on FirebaseException catch (e) {
      throw ServerException(
        e.message ?? 'Failed to create user document',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Unexpected error creating user document: $e');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw ServerException(
        e.message ?? 'Failed to send password reset email',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Unexpected error sending password reset email: $e');
    }
  }
}
