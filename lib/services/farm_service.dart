import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:enanas/data/farm_data.dart';

class FarmService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create farm (Step 1)
  Future<String> createFarm({
    required String farmName,
    required String location,
    required String registrationId,
    required double size,
    required DateTime dateOfOperation,
    String? imagePath,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      final docRef = await _firestore.collection('farms').add({
        'userId': user.uid,
        'farmName': farmName,
        'location': location,
        'registrationId': registrationId,
        'size': size,
        'dateOfOperation': Timestamp.fromDate(dateOfOperation),
        'imagePath':
            imagePath, // Note: In a real app, upload image to Storage first and save URL
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'step': 1,
      });

      print('Farm created with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating farm: $e');
      throw Exception('Failed to create farm: ${e.toString()}');
    }
  }

  // Save farm infrastructure data (Step 2)
  Future<void> saveFarmInfrastructure({
    required String farmId,
    required String waterSource,
    required String irrigationMethod,
    required String soilType,
    required String fertilizerProgram,
    required String pestControl,
  }) async {
    try {
      await _firestore.collection('farms').doc(farmId).update({
        'waterSource': waterSource,
        'irrigationMethod': irrigationMethod,
        'soilType': soilType,
        'fertilizerProgram': fertilizerProgram,
        'pestControl': pestControl,
        'updatedAt': FieldValue.serverTimestamp(),
        'step': 2,
      });
    } catch (e) {
      throw Exception('Failed to save farm infrastructure: ${e.toString()}');
    }
  }

  // Save farm plots
  Future<void> saveFarmPlots(
    String farmId,
    List<Map<String, dynamic>> plots,
  ) async {
    print('Attempting to save plots for farmId: $farmId');
    print('Plots data: $plots');

    try {
      final batch = _firestore.batch();
      final farmRef = _firestore.collection('farms').doc(farmId);

      // Update farm document to indicate step 3 completion
      batch.update(farmRef, {
        'step': 3,
        'plotsCount': plots.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Add plots to a subcollection
      final plotsCollection = farmRef.collection('plots');
      for (var plot in plots) {
        final docRef = plotsCollection.doc();
        batch.set(docRef, {...plot, 'createdAt': FieldValue.serverTimestamp()});
      }

      await batch.commit();
      print('Batch commit successful');
    } catch (e) {
      print('Error saving plots: $e');
      throw Exception('Failed to save farm plots: ${e.toString()}');
    }
  }

  // Save complete farm setup (Steps 1, 2, and 3)
  Future<void> saveCompleteFarmSetup(FarmData farmData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      final batch = _firestore.batch();
      final farmRef = _firestore.collection('farms').doc();

      // Farm Document Data
      final farmDocData = {
        'userId': user.uid,
        'farmName': farmData.farmName,
        'location': farmData.location,
        'registrationId': farmData.registrationId,
        'size': farmData.size,
        'dateOfOperation': Timestamp.fromDate(farmData.dateOfOperation!),
        'imagePath': farmData
            .imageFile
            ?.path, // Note: Should upload image to Storage in real app
        'waterSource': farmData.waterSource,
        'irrigationMethod': farmData.irrigationMethod,
        'soilType': farmData.soilType,
        'fertilizerProgram': farmData.fertilizerProgram,
        'pestControl': farmData.pestControl,
        'plotsCount': farmData.plots?.length ?? 0,
        'step': 3, // Completed
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      batch.set(farmRef, farmDocData);

      // Plots Subcollection
      if (farmData.plots != null) {
        final plotsCollection = farmRef.collection('plots');
        for (var plot in farmData.plots!) {
          final plotRef = plotsCollection.doc();
          batch.set(plotRef, {
            ...plot,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await batch.commit();
      print('Farm setup completed with ID: ${farmRef.id}');
    } catch (e) {
      print('Error saving complete farm setup: $e');
      throw Exception('Failed to save farm setup: ${e.toString()}');
    }
  }

  // Get farms stream for current user
  Stream<QuerySnapshot> getFarmsStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }
    return _firestore
        .collection('farms')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Get harvest schedules stream for a specific farm
  Stream<QuerySnapshot> getHarvestSchedules(String farmId) {
    return _firestore
        .collection('farms')
        .doc(farmId)
        .collection('harvest_schedules')
        .orderBy('estimatedDate', descending: false)
        .snapshots();
  }

  // Get single farm stream
  Stream<DocumentSnapshot> getFarmStream(String farmId) {
    return _firestore.collection('farms').doc(farmId).snapshots();
  }

  // Get plots stream for a specific farm
  Stream<QuerySnapshot> getPlots(String farmId) {
    return _firestore
        .collection('farms')
        .doc(farmId)
        .collection('plots')
        .snapshots();
  }

  // Update farm details
  Future<void> updateFarm(String farmId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('farms').doc(farmId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update farm: ${e.toString()}');
    }
  }

  // Add harvest schedule
  Future<void> addHarvestSchedule(
    String farmId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore
          .collection('farms')
          .doc(farmId)
          .collection('harvest_schedules')
          .add(data);
    } catch (e) {
      throw Exception('Failed to add harvest schedule: ${e.toString()}');
    }
  }

  // Update harvest schedule
  Future<void> updateHarvestSchedule(
    String farmId,
    String scheduleId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore
          .collection('farms')
          .doc(farmId)
          .collection('harvest_schedules')
          .doc(scheduleId)
          .update({...data, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      throw Exception('Failed to update harvest schedule: ${e.toString()}');
    }
  }

  // Update plot details
  Future<void> updatePlot(
    String farmId,
    String plotId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore
          .collection('farms')
          .doc(farmId)
          .collection('plots')
          .doc(plotId)
          .update({...data, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      throw Exception('Failed to update plot: ${e.toString()}');
    }
  }

  // Delete harvest schedule
  Future<void> deleteHarvestSchedule(String farmId, String scheduleId) async {
    try {
      await _firestore
          .collection('farms')
          .doc(farmId)
          .collection('harvest_schedules')
          .doc(scheduleId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete harvest schedule: ${e.toString()}');
    }
  }

  // Get single plot
  Future<DocumentSnapshot> getPlot(String farmId, String plotId) async {
    try {
      return await _firestore
          .collection('farms')
          .doc(farmId)
          .collection('plots')
          .doc(plotId)
          .get();
    } catch (e) {
      throw Exception('Failed to get plot: ${e.toString()}');
    }
  }

  // Get latest harvest schedule for a plot
  Future<QuerySnapshot> getLatestScheduleForPlot(
    String farmId,
    String plotId,
  ) async {
    try {
      return await _firestore
          .collection('farms')
          .doc(farmId)
          .collection('harvest_schedules')
          .where('plotId', isEqualTo: plotId)
          .get();
    } catch (e) {
      throw Exception('Failed to get latest schedule: ${e.toString()}');
    }
  }

  // Delete farm and all its subcollections
  Future<void> deleteFarm(String farmId) async {
    try {
      final batch = _firestore.batch();
      final farmRef = _firestore.collection('farms').doc(farmId);

      // 1. Delete all plots
      final plotsSnapshot = await farmRef.collection('plots').get();
      for (var doc in plotsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 2. Delete all harvest schedules
      final schedulesSnapshot =
          await farmRef.collection('harvest_schedules').get();
      for (var doc in schedulesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 3. Delete the farm document itself
      batch.delete(farmRef);

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete farm: ${e.toString()}');
    }
  }
}
