import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference announcements =
      FirebaseFirestore.instance.collection('announcements');

  // Add Announcement
  Future<void> addAnnouncement(Map<String, dynamic> data) {
    return announcements.add(data);
  }

  // Get Announcements Stream
  Stream<QuerySnapshot> getAnnouncementsStream() {
    return announcements.orderBy('dateTime', descending: true).snapshots();
  }

  // Toggle Like
  Future<void> toggleLike(String docId, bool currentLikeStatus, int currentLikes) {
    return announcements.doc(docId).update({
      'isLiked': !currentLikeStatus,
      'likes': currentLikeStatus ? currentLikes - 1 : currentLikes + 1,
    });
  }
}
