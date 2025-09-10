import 'dart:convert';
import 'dart:io';
import 'package:chat_app/core/constants/app_durations.dart';
import 'package:chat_app/core/constants/app_keys.dart';
import 'package:chat_app/core/constants/network_constants.dart';
import 'package:chat_app/core/constants/endpoints.dart';
import 'package:chat_app/core/errors/errors.dart';
import 'package:chat_app/core/errors/exceptions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart' as auth_api;

abstract class FirebaseHelper {
  static final _firestoreDatabase = FirebaseFirestore.instance;
  static final _firebaseAuth = FirebaseAuth.instance;
  static final _fcmInstance = FirebaseMessaging.instance;
  static final _storageRef = FirebaseStorage.instance;

  static FirebaseFirestore get firestoreDatabase => _firestoreDatabase;
  static get firebaseAuth => _firebaseAuth;
  static get fcmInstance => _fcmInstance;
  static get storageRef => _storageRef;

  static Future executeTransactionOnFiresStore(
      {required TransactionHandler actions}) async {
    _firestoreDatabase.runTransaction(
      actions,
      maxAttempts: 1,
      timeout: NetworkConstants.timeoutDuration,
    );
  }

  static Future<String> _getServerAccessTokenKey() async {
    http.Client client = await auth_api.clientViaServiceAccount(
      auth_api.ServiceAccountCredentials.fromJson(
          NetworkConstants.serviceAccountJson),
      NetworkConstants.googleApisScopes,
    );

    ///get the access token
    auth_api.AccessCredentials credentials =
        await auth_api.obtainAccessCredentialsViaServiceAccount(
            auth_api.ServiceAccountCredentials.fromJson(
                NetworkConstants.serviceAccountJson),
            NetworkConstants.googleApisScopes,
            client);

    client.close();

    return credentials.accessToken.data;
  }

  static User? getCurrentUserIfAuthenticated() {
    return _firebaseAuth.currentUser;
  }

  static Future<String> uploadFileToFirebaseStorage(
      {required String storagePath, required String filePath}) async {
    final file = File(filePath);
    final uploadResult = await _storageRef.ref(storagePath).putFile(file);
    return await uploadResult.ref.getDownloadURL();
  }

  ///Notification
  static Stream<RemoteMessage?> getNotificationStreamInForegroundMode() async* {
    yield* FirebaseMessaging.onMessage;
  }

  static getNotificationInBackgroundOrTerminateMode(
      {required BackgroundMessageHandler actionWhenReceiveNotification}) {
    FirebaseMessaging.onBackgroundMessage(
      actionWhenReceiveNotification,
    );
  }

  static Stream<RemoteMessage?>
      getNotificationInBackgroundModeWhenOpenApp() async* {
    yield* FirebaseMessaging.onMessageOpenedApp;
  }

  static Future<RemoteMessage>
      getNotificationInTerminateModeWhenOpenApp() async {
    final messageResult = await _fcmInstance.getInitialMessage();
    if (messageResult == null) {
      throw Exception('No Notification sent !');
    }
    return messageResult;
  }

  static Future<http.Response> _sendNotification({
    required String destination,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final String serverAccessTokenKey = await _getServerAccessTokenKey();

    final Map<String, dynamic> message = {
      AppKeys.messageKey: {
        AppKeys.tokenKey: destination,
        AppKeys.notificationKey: {
          AppKeys.titleKey: title,
          AppKeys.bodyKey: body,
        },
        AppKeys.dataKey: data
      }
    };

    final http.Response response = await http.post(
      Uri.parse(NetworkEndpoints.fcmEndpoint),
      headers: <String, String>{
        NetworkConstants.contentType: NetworkConstants.jsonContentType,
        AppKeys.authorizationKey:
            '${NetworkConstants.bearerAuthPrefix} $serverAccessTokenKey',
      },
      body: jsonEncode(message),
    );

    if (response.statusCode == NetworkConstants.successStatusCode) {
      return response;
    } else {
      throw Exception(response.reasonPhrase);
    }
  }

  static Future<http.Response> sendNotificationToUser({
    required String userToken,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final notifyResult = await _sendNotification(
        destination: userToken, title: title, body: body, data: data);
    return notifyResult;
  }

  static Future<String> requestPermissionForNotify() async {
    try {
      final settings = await _fcmInstance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        return 'Notification is enabled';
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        return 'You granted provisional permission';
      } else {
        return 'You declined or has not accepted permission';
      }
    } on FirebaseException catch (e) {
      return e.code;
    } catch (e) {
      return e.toString();
    }
  }

  ///

  static Future<UserCredential> registerAnonymousUser() async {
    final userCredential = await _firebaseAuth.signInAnonymously().timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
    return userCredential;
  }

  static Future<void> updateUser({
    String? email,
    String? displayName,
    String? password,
    String? photoUrl,
    PhoneAuthCredential? phone,
  }) async {
    void updateResult;
    if (_firebaseAuth.currentUser == null) {
      throw NoCurrentUserException();
    }
    if (email != null) {
      updateResult = await _firebaseAuth.currentUser!
          .verifyBeforeUpdateEmail(email)
          .timeout(
            NetworkConstants.timeoutDuration,
            onTimeout: () => NetworkConstants.callTimeOutCallback(),
          );
    }
    if (displayName != null) {
      updateResult = await _firebaseAuth.currentUser!
          .updateDisplayName(displayName)
          .timeout(
            NetworkConstants.timeoutDuration,
            onTimeout: () => NetworkConstants.callTimeOutCallback(),
          );
    }
    if (password != null) {
      updateResult =
          await _firebaseAuth.currentUser!.updatePassword(password).timeout(
                NetworkConstants.timeoutDuration,
                onTimeout: () => NetworkConstants.callTimeOutCallback(),
              );
    }
    if (photoUrl != null) {
      updateResult =
          await _firebaseAuth.currentUser!.updatePhotoURL(photoUrl).timeout(
                NetworkConstants.timeoutDuration,
                onTimeout: () => NetworkConstants.callTimeOutCallback(),
              );
    }
    if (phone != null) {
      updateResult =
          await _firebaseAuth.currentUser!.updatePhoneNumber(phone).timeout(
                NetworkConstants.timeoutDuration,
                onTimeout: () => NetworkConstants.callTimeOutCallback(),
              );
    }
    return updateResult;
  }

  static Future<UserCredential> registerUserWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final userCredential = await _firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password)
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
    return userCredential;
  }

  static Future<UserCredential> signInUserWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final userCredential = await _firebaseAuth
        .signInWithEmailAndPassword(email: email, password: password)
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
    return userCredential;
  }

  static Future<UserCredential> convertAnonymousUserToPermanent(
      {required AuthCredential credential}) async {
    final user = _firebaseAuth.currentUser;
    if (user != null && user.isAnonymous) {
      final userCredential = await user.linkWithCredential(credential).timeout(
            NetworkConstants.timeoutDuration,
            onTimeout: () => NetworkConstants.callTimeOutCallback(),
          );
      return userCredential;
    } else if (user == null) {
      throw FirebaseException(
          plugin: AppErrors.noUserMessage, code: AppErrors.noUserMessage);
    } else if (!user.isAnonymous) {
      throw FirebaseException(
          plugin: AppErrors.userPermanentMessage,
          code: AppErrors.userPermanentMessage);
    } else {
      throw FirebaseException(
          plugin: AppErrors.unknownErrorMessage,
          code: AppErrors.unknownErrorMessage);
    }
  }

  static Future<AuthCredential> fetchGoogleCredential() async {
    final googleInstance = GoogleSignIn();
    final GoogleSignInAccount? googleUser =
        await googleInstance.signIn().timeout(
              NetworkConstants.timeoutDuration,
              onTimeout: () => NetworkConstants.callTimeOutCallback(),
            );

    final GoogleSignInAuthentication? googleAuth =
        await googleUser?.authentication.timeout(
      NetworkConstants.timeoutDuration,
      onTimeout: () => NetworkConstants.callTimeOutCallback(),
    );

    final googleAuthCredential = GoogleAuthProvider.credential(
      accessToken: googleAuth?.accessToken,
      idToken: googleAuth?.idToken,
    );

    await googleInstance.signOut().timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
    return googleAuthCredential;
  }

  static Future<void> logout() async {
    if (_firebaseAuth.currentUser == null) {
      throw NoCurrentUserException();
    }
    return await _firebaseAuth.signOut().timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
  }

  static bool isUserAuthenticatedExist() {
    return _firebaseAuth.currentUser != null;
  }

  static Future<String> addDataToCollection(
      {required String collection,
      Map<String, dynamic>? data,
      String? docId}) async {
    final colRef = _firestoreDatabase.collection(collection);
    if (docId != null) {
      await colRef.doc(docId).set(data ?? {}).timeout(
            AppDurations.d2Sec,
            onTimeout: () => NetworkConstants.callTimeOutCallback(),
          );
      return docId;
    } else {
      final docRef = await colRef.add(data ?? {}).timeout(
            AppDurations.d2Sec,
            onTimeout: () => NetworkConstants.callTimeOutCallback(),
          );
      return docRef.id;
    }
  }

  static Future<void> updateData(
      {required String collection,
      required String docId,
      Map<String, dynamic>? data}) async {
    await _firestoreDatabase
        .collection(collection)
        .doc(docId)
        .set(data ?? {}, SetOptions(merge: true))
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
  }

  static Future<void> clearNestedDoc({
    required String collection1,
    required String collection2,
    required String docId1,
    required String docId2,
  }) async {
    await _firestoreDatabase
        .collection(collection1)
        .doc(docId1)
        .collection(collection2)
        .doc(docId2)
        .delete()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
  }

  static Future<void> updateNestedData(
      {required String collection1,
      required String collection2,
      required String docId1,
      required String docId2,
      Map<String, dynamic>? data}) async {
    await _firestoreDatabase
        .collection(collection1)
        .doc(docId1)
        .collection(collection2)
        .doc(docId2)
        .set(data ?? {}, SetOptions(merge: true))
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> addDocStream({
    required String collection,
    String? docId,
  }) async* {
    yield* _firestoreDatabase.collection(collection).doc(docId).snapshots();
  }

  static Stream<User?> addAuthStream() async* {
    yield* _firebaseAuth.authStateChanges();
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> addNestedDocStream({
    required String collection1,
    required String collection2,
    required String docId1,
    required String docId2,
  }) async* {
    yield* _firestoreDatabase
        .collection(collection1)
        .doc(docId1)
        .collection(collection2)
        .doc(docId2)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> addCollectionStream({
    required String collection1,
    required String collection2,
    required String docId,
  }) async* {
    yield* _firestoreDatabase
        .collection(collection1)
        .doc(docId)
        .collection(collection2)
        .snapshots();
  }

  static Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      fetchAllDocsData({
    required String collection,
    String? filterKeyword = "",
    dynamic filterValue,
  }) async {
    final querySnapshot = await _firestoreDatabase
        .collection(collection)
        .where(filterKeyword!, isNotEqualTo: filterValue)
        .get()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );

    return querySnapshot.docs;
  }

  static Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      fetchAllDocsDataByRangeFilter({
    required String collection,
    String? filterKeyword = "",
    List<Object>? filterValuesRange,
  }) async {
    final querySnapshot = await _firestoreDatabase
        .collection(collection)
        .where(filterKeyword!, whereIn: filterValuesRange)
        .get()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );

    return querySnapshot.docs;
  }

  static Future<Map<String, dynamic>?> fetchSingleDocData({
    required String collection,
    required String docId,
  }) async {
    final docSnapshot = await _firestoreDatabase
        .collection(collection)
        .doc(docId)
        .get()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );

    return docSnapshot.data();
  }

  static Future<Map<String, dynamic>?> fetchSingleDocDataFromNestedCollection({
    required String collection1,
    required String collection2,
    required String docId1,
    required String docId2,
  }) async {
    final docSnapshot = await _firestoreDatabase
        .collection(collection1)
        .doc(docId1)
        .collection(collection2)
        .doc(docId2)
        .get()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );

    return docSnapshot.data();
  }

  static Future<bool> isDocExist({
    required String collection,
    required String docId,
  }) async {
    final docSnapshot = await _firestoreDatabase
        .collection(collection)
        .doc(docId)
        .get()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );

    return docSnapshot.exists;
  }

  static Future<void> deleteAllCollectionDocs({
    required String collection,
  }) async {
    await _firestoreDatabase
        .collection(collection)
        .get()
        .timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        )
        .then((snapshot) {
      for (DocumentSnapshot ds in snapshot.docs) {
        ds.reference.delete();
      }
    });
  }

  static Future<void> deleteSingleCollectionDoc(
      {required String collection, required String docId}) async {
    await _firestoreDatabase.collection(collection).doc(docId).delete().timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
  }

  static Future<String> getDeviceToken() async {
    final token = await _fcmInstance.getToken().timeout(
          NetworkConstants.timeoutDuration,
          onTimeout: () => NetworkConstants.callTimeOutCallback(),
        );
    if (token == null) {
      throw NoDeviceTokenException();
    }
    return token;
  }
}
