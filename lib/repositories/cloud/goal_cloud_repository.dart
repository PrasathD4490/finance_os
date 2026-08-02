import 'package:cloud_firestore/cloud_firestore.dart';

import '../../database/models/goal_model.dart';
import '../../services/firestore_service.dart';

class GoalCloudRepository {
  final FirestoreService firestore = FirestoreService();

  Future<void> addGoal(GoalModel goal) async {
    await firestore.collection("goals").add({
      "title": goal.title,
      "targetAmount": goal.targetAmount,
      "savedAmount": goal.savedAmount,
      "targetDate": goal.targetDate.toIso8601String(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamGoals() {
    return firestore.collection("goals").snapshots();
  }
}
