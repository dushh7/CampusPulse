import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../models/item_report_draft.dart';
import '../../../models/item_report_record.dart';
import 'item_report_firestore_mapper.dart';
import 'item_report_repository.dart';

class FirebaseItemReportRepository implements ItemReportRepository {
  static const _maximumPhotoBytes = 10 * 1024 * 1024;
  static const _publicItemsCollection = 'items';
  static const _userReportsCollection = 'item_reports';
  static const _photoRoot = 'item-photos';

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  @override
  Future<ItemReportRecord> submit(ItemReportDraft draft) async {
    _requireFirebaseApp();
    final userId = _requireUserId();
    final itemReference = _firestore.collection(_publicItemsCollection).doc();
    final now = DateTime.now();
    final storagePath = draft.photoPath == null
        ? null
        : '$_photoRoot/${itemReference.id}/photo';
    Reference? uploadedPhoto;

    if (draft.photoPath != null && storagePath != null) {
      uploadedPhoto = await _uploadPhoto(
        localPath: draft.photoPath!,
        storagePath: storagePath,
        mimeType: draft.photoMimeType,
        ownerUid: userId,
      );
    }

    final publicFields = ItemReportFirestoreMapper.toPublicFields(
      draft: draft,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    );
    final privateFields = ItemReportFirestoreMapper.toPrivateFields(
      draft: draft,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
      photoStoragePath: storagePath,
    );
    final batch = _firestore.batch()
      ..set(itemReference, publicFields)
      ..set(
        _firestore
            .collection('users')
            .doc(userId)
            .collection(_userReportsCollection)
            .doc(itemReference.id),
        privateFields,
      );

    try {
      await batch.commit();
    } on FirebaseException catch (error) {
      if (uploadedPhoto != null) {
        try {
          await uploadedPhoto.delete();
        } on FirebaseException catch (cleanupError) {
          throw ItemReportFailure(
            '${_messageForFirebaseError(error)} '
            'The uploaded photo could not be removed '
            '(${cleanupError.code}); check Firebase Storage.',
          );
        }
      }
      throw ItemReportFailure(_messageForFirebaseError(error));
    }

    return ItemReportRecord(
      id: itemReference.id,
      type: draft.type,
      name: draft.name,
      category: draft.category,
      description: draft.description,
      eventDate: draft.eventDate,
      location: draft.location,
      status: 'open',
      createdAt: now,
      contactPreference: draft.contactPreference,
      identifyingDetails: draft.identifyingDetails,
      photoStoragePath: storagePath,
    );
  }

  @override
  Stream<List<ItemReportRecord>> watchMyReports() {
    late final String userId;
    try {
      _requireFirebaseApp();
      userId = _requireUserId();
    } on ItemReportFailure catch (error) {
      return Stream.error(error);
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection(_userReportsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => ItemReportRecord.fromPrivateMap(
                  document.id,
                  document.data(),
                ),
              )
              .toList(growable: false),
        );
  }

  @override
  Stream<List<ItemReportRecord>> watchActiveReports({ItemReportType? type}) {
    if (Firebase.apps.isEmpty) {
      return Stream.error(
        const ItemReportFailure('Configure Firebase to browse campus reports.'),
      );
    }
    if (FirebaseAuth.instance.currentUser == null) {
      return Stream.error(
        const ItemReportFailure(
          'Sign in again before browsing campus reports.',
        ),
      );
    }

    Query<Map<String, dynamic>> query = _firestore
        .collection(_publicItemsCollection)
        .where('status', isEqualTo: 'open');
    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    return query
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => ItemReportRecord.fromPublicMap(
                  document.id,
                  document.data(),
                ),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<String> photoDownloadUrl(String storagePath) async {
    _requireFirebaseApp();
    _requireStorageBucket();
    try {
      return await _storage.ref(storagePath).getDownloadURL();
    } on FirebaseException catch (error) {
      throw ItemReportFailure(_messageForFirebaseError(error));
    }
  }

  Future<Reference> _uploadPhoto({
    required String localPath,
    required String storagePath,
    required String? mimeType,
    required String ownerUid,
  }) async {
    final file = File(localPath);
    try {
      if (!await file.exists()) {
        throw const ItemReportFailure(
          'The selected photo is no longer available. Choose it again.',
        );
      }
      if (await file.length() > _maximumPhotoBytes) {
        throw const ItemReportFailure(
          'The photo is larger than 10 MB. Choose a smaller image.',
        );
      }
    } on FileSystemException {
      throw const ItemReportFailure(
        'The selected photo could not be read. Choose it again.',
      );
    }

    final contentType = _imageContentType(localPath, mimeType);
    try {
      _requireStorageBucket();
      final reference = _storage.ref(storagePath);
      await reference.putFile(
        file,
        SettableMetadata(
          contentType: contentType,
          customMetadata: {'ownerUid': ownerUid},
        ),
      );
      return reference;
    } on FirebaseException catch (error) {
      throw ItemReportFailure(
        'Photo upload failed. ${_messageForFirebaseError(error)}',
      );
    }
  }

  String _imageContentType(String path, String? declaredMimeType) {
    if (declaredMimeType != null &&
        const {
          'image/jpeg',
          'image/png',
          'image/webp',
          'image/heic',
        }.contains(declaredMimeType.toLowerCase())) {
      return declaredMimeType.toLowerCase();
    }

    final extension = path.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' || 'heif' => 'image/heic',
      _ => throw const ItemReportFailure(
        'This photo format is not supported. Choose a JPEG, PNG, WebP, or '
        'HEIC image.',
      ),
    };
  }

  String _requireUserId() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw const ItemReportFailure(
        'Sign in again before submitting or viewing reports.',
      );
    }
    return userId;
  }

  void _requireFirebaseApp() {
    if (Firebase.apps.isEmpty) {
      throw const ItemReportFailure(
        'Configure Firebase before submitting or viewing reports.',
      );
    }
  }

  void _requireStorageBucket() {
    if (Firebase.app().options.storageBucket?.isNotEmpty != true) {
      throw const ItemReportFailure(
        'Set FIREBASE_STORAGE_BUCKET to your Firebase Storage bucket before '
        'uploading or viewing photos.',
      );
    }
  }

  String _messageForFirebaseError(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' =>
        'Firebase denied this request. Check the Firestore and Storage '
            'security rules.',
      'unauthenticated' =>
        'Your sign-in expired. Sign in again and retry the report.',
      'unavailable' =>
        'Firebase is temporarily unavailable. Check your connection and retry.',
      'failed-precondition' =>
        'Firebase needs an index or service configuration. Check the Firebase '
            'console for details.',
      _ => 'Firebase request failed (${error.code}). Please retry.',
    };
  }
}
