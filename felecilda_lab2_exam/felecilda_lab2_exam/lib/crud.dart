import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CrudService {
  CollectionReference<Map<String, dynamic>> get tasks {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('A signed-in user is required to access tasks.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('tasks');
  }

  Future<void> addTask(String task) async {
    await tasks.add({'task': task, 'created_at': Timestamp.now()});
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTasks() {
    return tasks.orderBy('created_at', descending: true).snapshots();
  }

  Future<void> updateTask(String id, String task) {
    return tasks.doc(id).update({'task': task});
  }

  Future<void> deleteTask(String id) {
    return tasks.doc(id).delete();
  }
}
