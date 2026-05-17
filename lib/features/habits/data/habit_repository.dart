import 'package:cloud_firestore/cloud_firestore.dart';
import 'habit.dart';

class HabitRepository {
  final String uid;
  final FirebaseFirestore _firestore;

  HabitRepository(this.uid) : _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(uid).collection('habits');

  Stream<List<Habit>> watchHabits() {
    return _collection
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => Habit.fromMap(doc.data())).toList());
  }

  Future<void> addHabit(Habit habit) async {
    await _collection.doc(habit.id).set(habit.toMap());
  }

  Future<void> updateHabit(Habit habit) async {
    await _collection.doc(habit.id).update(habit.toMap());
  }

  Future<void> deleteHabit(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> toggleCompletion(Habit habit, DateTime date) async {
    final key = Habit.dateKey(date);
    final current = List<String>.from(habit.completedDates);

    if (current.contains(key)) {
      current.remove(key);
    } else {
      current.add(key);
    }

    await _collection.doc(habit.id).update({'completedDates': current});
  }
}
