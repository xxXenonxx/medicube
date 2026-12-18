import 'package:firebase_auth/firebase_auth.dart';

import '../firebase_options.dart';
import '../contract/services.dart';


class FirebaseAuthService implements AuthService {
  final FirebaseAuth auth;

  FirebaseAuthService({FirebaseAuth? auth})
    : auth = auth ?? FirebaseAuth.instance;

  @override
  String? get currentEmail{
    return auth.currentUser?.email;
  }


  @override
  Future<void> signIn(String email, String password) async{
    try {
      await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? e.code);
    }

}


  @override
  Future<void> register(String email, String password)async{
    try {
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? e.code);
    }

  }

  @override
  Future<void> signOut () async {
    await auth.signOut();
  }
}

// otherwise FirebaseAuth.instance. On
//failure throw AuthFailure(e.message ?? e.code).
